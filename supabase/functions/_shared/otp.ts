// OTP helpers. Codes are never stored in plain text: only an HMAC of phone + code.
import { normalizeSaudiMobile } from "./phone.ts";

async function hmacHex(secret: string, message: string): Promise<string> {
  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, encoder.encode(message));
  return Array.from(new Uint8Array(sig)).map((b) => b.toString(16).padStart(2, "0")).join("");
}

export function hashOTP(phone: string, code: string, secret: string): Promise<string> {
  return hmacHex(secret, `otp:${phone}:${code}`);
}

/** The password of the synthetic email account behind a phone number. Deterministic from a
 *  server secret, so it never needs storing and the user never sees it. */
export function derivePassword(phone: string, secret: string): Promise<string> {
  return hmacHex(secret, `munyati:${phone}`);
}

/** A 6-digit code from a CSPRNG. */
export function generateOTP(): string {
  const buf = new Uint32Array(1);
  crypto.getRandomValues(buf);
  return String(100000 + (buf[0] % 900000));
}

/** The fixed test code, or null when DEV_OTP_CODE is not a 6-digit value. */
function devCode(): string | null {
  const code = (Deno.env.get("DEV_OTP_CODE") ?? "").replace(/[^\d]/g, "");
  return /^\d{6}$/.test(code) ? code : null;
}

/** Test numbers that accept a fixed code. Only active when both env vars are set, so a
 *  missing variable can never open a back door. DEV_PHONES entries may be in any Saudi
 *  format ("05…", "9665…", "+9665…"), separated by commas or new lines; quotes (straight
 *  or curly) and other stray characters are ignored. */
export function isDevPhone(phone: string): boolean {
  if (!devCode()) return false;
  return (Deno.env.get("DEV_PHONES") ?? "")
    .split(/[,;\n]+/)
    .map((s) => normalizeSaudiMobile(s.replace(/[^\d+٠-٩۰-۹]/g, "")))
    .includes(phone);
}

/** The code to use for a test number in send-otp, or null for a normal number. */
export function devCodeFor(phone: string): string | null {
  return isDevPhone(phone) ? devCode() : null;
}

export function devBypass(phone: string, code: string): boolean {
  return isDevPhone(phone) && code === devCode();
}
