"use server";
import { supabaseServer } from "@/lib/supabase/server";
import { done, rpcError, str, optStr, bool, num } from "@/lib/act";

export async function reviewProvider(form: FormData) {
  const id = str(form, "id");
  const supabase = await supabaseServer();
  const result = await supabase.rpc("admin_review_provider", {
    p_provider: id, p_status: str(form, "status"), p_note: optStr(form, "note"), p_verified: bool(form, "verified"),
  });
  return done(str(form, "back_path") || `/providers/${id}`, rpcError(result), ["تم حفظ القرار وإشعار مقدّمة الخدمة", "Decision saved and the provider notified"]);
}

export async function setServiceStatus(form: FormData) {
  const supabase = await supabaseServer();
  const result = await supabase.rpc("admin_set_service_status", {
    p_service: str(form, "service"), p_status: str(form, "status"), p_note: optStr(form, "note"),
  });
  return done(str(form, "back") || "/providers", rpcError(result));
}

export async function grantSubscription(form: FormData) {
  const id = str(form, "id");
  const supabase = await supabaseServer();
  const result = await supabase.rpc("admin_grant_subscription", {
    p_provider: id, p_plan: str(form, "plan"), p_months: num(form, "months"), p_note: optStr(form, "note"),
  });
  return done(`/providers/${id}`, rpcError(result), ["تمت إضافة المدة", "Free time granted"]);
}

/** Gives a provider a plan for free with no end date, or removes it (empty plan). */
export async function setFreeAccount(form: FormData) {
  const id = str(form, "id");
  const plan = optStr(form, "plan");
  const supabase = await supabaseServer();
  const result = await supabase.rpc("admin_set_free_account", {
    p_provider: id, p_plan: plan, p_note: optStr(form, "note"),
  });
  return done(`/providers/${id}`, rpcError(result), plan
    ? ["تم تفعيل الحساب المجاني", "Free account turned on"]
    : ["تم إلغاء الحساب المجاني", "Free account removed"]);
}
