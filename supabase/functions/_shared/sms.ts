// One SMS client for OTP, booking updates and (later) marketing campaigns.
// Provider is picked by the SMS_PROVIDER secret:
//   - "oursms" (default): POST https://api.oursms.com/msgs/sms with a Bearer key (docs/research/oursms.md).
//     Secrets: OURSMS_API_KEY, OURSMS_SENDER, OURSMS_SENDER_AD (promotional).
//   - "twilio" (temporary, until the OurSMS account is ready): Programmable Messaging REST API.
//     Secrets: TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and either TWILIO_MESSAGING_SERVICE_SID
//     or TWILIO_FROM (a registered alphanumeric sender such as "Munyati", or a Twilio number).
//     An API key can replace the auth token: TWILIO_API_KEY_SID + TWILIO_API_KEY_SECRET.
// Switching back to OurSMS is only `SMS_PROVIDER=oursms`; send-otp and send-sms don't change.
import { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { requireEnv } from "./http.ts";

export type SmsKind = "otp" | "transactional" | "promotional";

export interface SmsResult {
  ok: boolean;
  /** Arabic, user-safe message when not ok. Provider details stay in the logs. */
  error?: string;
}

interface ProviderReply {
  ok: boolean;
  status: number;
  text: string;
  /** Billed parts when the provider reports them. */
  segments?: number;
  /** True when the failure is on our side (sender, balance, region) rather than the number. */
  unavailable: boolean;
}

const TRY_LATER = "تعذّر إرسال الرسالة حالياً، حاولي لاحقاً";
const TRY_AGAIN = "فشل إرسال الرسالة، حاولي مرة أخرى";

/** Sends one SMS and records it in `sms_log` (for cost and delivery reporting). */
export async function sendSms(
  admin: SupabaseClient,
  to: string,
  body: string,
  kind: SmsKind,
  purpose: string,
): Promise<SmsResult> {
  const provider = (Deno.env.get("SMS_PROVIDER") ?? "oursms").trim().toLowerCase();
  const reply = provider === "twilio" ? await sendTwilio(to, body) : await sendOurSms(to, body, kind);
  const segments = reply.segments ?? Math.max(1, Math.ceil(body.length / 70)); // Arabic is UCS-2: 70 chars per part

  await admin.from("sms_log").insert({
    phone: to,
    kind,
    purpose,
    segments,
    status: reply.ok ? "sent" : "failed",
    provider_status: reply.status,
    provider_response: `${provider}: ${reply.text}`.slice(0, 1000),
  });

  if (reply.ok) return { ok: true };
  console.error(`${provider} rejected (${reply.status}): ${reply.text}`);
  return { ok: false, error: reply.unavailable ? TRY_LATER : TRY_AGAIN };
}

async function sendOurSms(to: string, body: string, kind: SmsKind): Promise<ProviderReply> {
  const apiKey = requireEnv("OURSMS_API_KEY");
  // Promotional traffic must use the separately registered "-AD" sender name.
  const sender = kind === "promotional" ? requireEnv("OURSMS_SENDER_AD") : requireEnv("OURSMS_SENDER");

  const response = await fetch("https://api.oursms.com/msgs/sms", {
    method: "POST",
    headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      src: sender,
      dests: [to],
      body,
      msgClass: kind === "promotional" ? "promotional" : "transactional",
      priority: kind === "otp" ? 1 : 0,
      validity: kind === "otp" ? 10 : 1440,
      maxParts: kind === "otp" ? 1 : 3,
    }),
  });
  const text = await response.text();
  const unavailable = ["6307", "Source address not allowed", "1008", "Insufficient balance"]
    .some((marker) => text.includes(marker)); // sender not approved yet / no balance
  return { ok: response.ok, status: response.status, text, unavailable };
}

// Twilio error codes that mean "our account can't send right now", not "bad number".
// 20003 auth, 21408 region (Geo Permissions) off, 21212/21606/21659 bad From,
// 20429/14107 rate limit, 30001 queue overflow, 30002 account suspended.
const TWILIO_UNAVAILABLE = new Set([20003, 20429, 14107, 21212, 21408, 21606, 21659, 30001, 30002]);

async function sendTwilio(to: string, body: string): Promise<ProviderReply> {
  const accountSid = requireEnv("TWILIO_ACCOUNT_SID");
  const keySid = Deno.env.get("TWILIO_API_KEY_SID");
  const user = keySid || accountSid;
  const password = keySid ? requireEnv("TWILIO_API_KEY_SECRET") : requireEnv("TWILIO_AUTH_TOKEN");

  const form = new URLSearchParams({ To: to, Body: body });
  const messagingService = Deno.env.get("TWILIO_MESSAGING_SERVICE_SID");
  if (messagingService) form.set("MessagingServiceSid", messagingService);
  else form.set("From", requireEnv("TWILIO_FROM"));

  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${encodeURIComponent(accountSid)}/Messages.json`,
    {
      method: "POST",
      headers: {
        Authorization: `Basic ${btoa(`${user}:${password}`)}`,
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: form,
    },
  );
  const text = await response.text();
  let code: number | undefined;
  let segments: number | undefined;
  try {
    const parsed = JSON.parse(text);
    code = typeof parsed.code === "number" ? parsed.code : undefined;
    const parts = Number(parsed.num_segments);
    segments = Number.isFinite(parts) && parts > 0 ? parts : undefined;
  } catch { /* non-JSON error page */ }
  const unavailable = response.status === 401 || response.status >= 500 ||
    (code !== undefined && TWILIO_UNAVAILABLE.has(code));
  return { ok: response.ok, status: response.status, text, segments, unavailable };
}
