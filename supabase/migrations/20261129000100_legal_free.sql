-- Munyati is free for providers (providers_free): the privacy policy and provider terms no longer
-- describe subscriptions, trials or Tap payments.

update public.cms_pages set body_markdown = $md$Last updated: 28 November 2026

This policy explains how Munyati ("the platform", "we") collects, uses and protects your personal data under the Saudi Personal Data Protection Law (PDPL). Munyati is operated by [company name as in the commercial registration], CR no. [number].

## 1. Data we collect

**Account data:** mobile number, name, account type (bride or service provider) and app language.

**Bride data:** chosen cities, wedding date (optional), budget (optional) and favorites.

**Provider data:** business name, categories and cities, commercial registration or freelance certificate number and documents attached to the application, services, photos and prices, stores (address, location, contact links), and payout methods (IBAN, instant-transfer number or wallet, and account-holder name).

**Booking and payment data:** booking details, times and status history, and transfer receipt images with the amount, transfer time and sending bank. We never receive booking money and never access your bank accounts.

**Content you add:** reviews and replies, reports and support tickets.

**Device and usage data:** push notification token, app version, in-app usage events (such as viewing a service or searching) and crash reports.

**Location:** used only while the map is open, to show nearby providers. We don't store it on our servers. The camera and photo library are used only when you choose to upload a photo.

## 2. Why we use your data

- To create your account and verify your mobile number with a one-time code.
- To show services that fit your city and budget.
- To carry out bookings between brides and providers and send the related notifications and text messages.
- To review provider applications.
- To prevent fraud, including detecting reused receipts, and to handle reports and disputes.
- To improve the app, fix errors and produce aggregated statistics, including the statistics providers see about their own services.

We process your data based on your consent, to provide the service you asked for, to meet our legal obligations and for our legitimate interest in protecting the platform and its users.

## 3. Who we share it with

- **The other party to a booking:** the provider sees the bride's name, the booking details and the receipt; the bride sees the payment details the provider added. Mobile numbers are not shown to the other party.
- **Reviews:** public reviews show a shortened name (only the first two letters of each word).
- **Service providers working for us:** Supabase (database and file hosting), Google Firebase (notifications, usage analytics and crash reports) and OurSMS (text messages). They process data only on our instructions.
- **Authorities:** when the law requires it.

We don't sell your data, show ads or track you across other apps or websites.

## 4. Transfers outside Saudi Arabia

Some data is hosted by service providers whose servers are outside the Kingdom (including the European Union). We apply the safeguards the law requires when data is transferred.

## 5. Retention

We keep your data while your account exists. When you delete your account we delete or anonymise your personal data and keep only what the law requires (such as booking and payment records), unlinked from your identity where possible, for the period the law sets.

## 6. Your rights

You can access your data, get a copy, correct it, delete it and withdraw your consent. You can edit most data in the app and delete your account from "Profile → Delete account" or the [account deletion page](https://munyati.co/delete-account). For anything else, email contact@munyati.co and we'll reply within 30 days. You can also complain to the Saudi Data & AI Authority (SDAIA).

## 7. Security

Access is restricted so each user sees only their own data, receipts are kept in private storage and shown only through short-lived links, and admin actions are logged.

## 8. Age

Munyati is for people aged 18 or over.

## 9. Changes

We may update this policy. We'll post the new version here with its date and tell you in the app if a change is significant.

## 10. Contact

[Company name], [national address]. Email: contact@munyati.co
$md$, updated_at = now()
where slug = 'privacy' and lang = 'en';

update public.cms_pages set body_markdown = $md$آخر تحديث: 28 نوفمبر 2026

توضّح هذه السياسة كيف تجمع منيتي («المنصة» أو «نحن») بياناتك الشخصية وتستخدمها وتحميها، وفقاً لنظام حماية البيانات الشخصية في المملكة العربية السعودية. تُشغَّل منيتي من قِبَل [اسم المنشأة كما في السجل التجاري]، سجل تجاري رقم [رقم السجل].

## 1. البيانات التي نجمعها

**بيانات الحساب:** رقم الجوال، والاسم، ونوع الحساب (عروس أو مقدّمة خدمة)، ولغة التطبيق.

**بيانات العروس:** المدن المختارة، وتاريخ الزفاف (اختياري)، والميزانية (اختيارية)، والمفضّلة.

**بيانات مقدّمة الخدمة:** اسم النشاط، والفئات والمدن، ورقم السجل التجاري أو وثيقة العمل الحر والمستندات المرفقة بطلب الانضمام، والخدمات والصور والأسعار، والمتاجر (العنوان والموقع وروابط التواصل)، وطرق استلام المبالغ (الآيبان أو رقم التحويل الفوري أو المحفظة واسم صاحب الحساب).

**بيانات الحجوزات والدفع:** تفاصيل الحجز ومواعيده وسجلّ حالاته، وصور إيصالات التحويل مع المبلغ ووقت التحويل والبنك المحوِّل. لا نستلم مبالغ الحجوزات ولا نطّلع على حساباتك البنكية.

**المحتوى الذي تضيفينه:** التقييمات والردود، والبلاغات، وتذاكر الدعم.

**بيانات الجهاز والاستخدام:** رمز الإشعارات، وإصدار التطبيق، وأحداث الاستخدام داخل التطبيق (مثل مشاهدة خدمة أو البحث)، وتقارير الأعطال.

**الموقع:** يُستخدم موقعك أثناء فتح الخريطة فقط لعرض مقدّمات الخدمة القريبات، ولا نحفظه في خوادمنا. الكاميرا ومكتبة الصور تُستخدم فقط عندما تختارين رفع صورة.

## 2. لماذا نستخدم بياناتك

- لإنشاء حسابك والتحقق من رقم جوالك برمز لمرة واحدة.
- لعرض الخدمات المناسبة لمدينتك وميزانيتك.
- لتنفيذ الحجوزات بين العروس ومقدّمة الخدمة وإرسال الإشعارات والرسائل النصية المتعلقة بها.
- لمراجعة طلبات انضمام مقدّمات الخدمة.
- لمنع الاحتيال، ومنها كشف الإيصالات المكررة، ولمعالجة البلاغات والنزاعات.
- لتحسين التطبيق وإصلاح الأعطال وإعداد إحصاءات مجمّعة، ومنها إحصاءات تُعرض لمقدّمة الخدمة عن خدماتها.

نعالج بياناتك بناءً على موافقتك، ولتنفيذ الخدمة التي طلبتِها، وللوفاء بالتزاماتنا النظامية، ولمصلحتنا المشروعة في حماية المنصة ومستخدميها.

## 3. مع من نشارك بياناتك

- **الطرف الآخر في الحجز:** ترى مقدّمة الخدمة اسم العروس وتفاصيل الحجز والإيصال، وترى العروس بيانات الدفع التي أضافتها مقدّمة الخدمة. لا يُعرض رقم الجوال للطرف الآخر.
- **التقييمات:** تظهر التقييمات العامة باسم مختصر (أول حرفين من كل كلمة فقط).
- **مزوّدو خدمات يعملون لصالحنا:** Supabase (استضافة قاعدة البيانات والملفات)، وGoogle Firebase (الإشعارات وتحليلات الاستخدام وتقارير الأعطال)، وOurSMS (الرسائل النصية). يلتزمون بمعالجة البيانات وفق تعليماتنا فقط.
- **الجهات المختصة:** عندما يطلب النظام ذلك.

لا نبيع بياناتك، ولا نعرض إعلانات، ولا نتتبّعك عبر تطبيقات أو مواقع أخرى.

## 4. نقل البيانات خارج المملكة

تُستضاف بعض البيانات لدى مزوّدي خدمات خوادمهم خارج المملكة (منها الاتحاد الأوروبي). نتّخذ الضمانات التي يتطلبها النظام لحماية بياناتك عند نقلها.

## 5. مدة الاحتفاظ

نحتفظ ببياناتك ما دام حسابك قائماً. عند حذف حسابك نحذف بياناتك الشخصية أو نجعلها مجهولة الهوية، ونحتفظ فقط بما يلزمنا النظام بالاحتفاظ به (مثل سجلات الحجوزات والمدفوعات) دون ربطه بهويتك قدر الإمكان، وللمدة التي يحددها النظام.

## 6. حقوقك

يحق لك الاطلاع على بياناتك، وطلب نسخة منها، وتصحيحها، وحذفها، والرجوع عن موافقتك. يمكنك تعديل معظم بياناتك من التطبيق، وحذف حسابك من «حسابي ← حذف الحساب» أو من [صفحة حذف الحساب](https://munyati.co/delete-account). لأي طلب آخر راسلينا على contact@munyati.co وسنرد خلال 30 يوماً. ويحق لك تقديم شكوى إلى الهيئة السعودية للبيانات والذكاء الاصطناعي (سدايا).

## 7. حماية البيانات

نقيّد الوصول إلى البيانات بحيث لا يرى كل مستخدم إلا ما يخصّه، وتُحفظ الإيصالات في مخزن خاص ولا تُعرض إلا عبر روابط مؤقتة، وتُسجَّل إجراءات فريق الإدارة.

## 8. العمر

منيتي مخصّصة لمن أتمّ 18 عاماً.

## 9. التعديلات

قد نحدّث هذه السياسة، وسننشر النسخة الجديدة هنا مع تاريخ التحديث، ونبلغك داخل التطبيق إذا كان التغيير جوهرياً.

## 10. التواصل

[اسم المنشأة]، [العنوان الوطني]. البريد: contact@munyati.co
$md$, updated_at = now()
where slug = 'privacy' and lang = 'ar';

update public.cms_pages set body_markdown = $md$Last updated: 28 November 2026

These terms apply to service providers in addition to the [terms of use](https://munyati.co/en/terms).

## 1. Joining and approval

- You submit an application with your business details, categories, cities and commercial registration or freelance certificate number.
- Your services are shown to brides only after the Munyati team reviews and approves your application. We may decline any application or ask for more documents.
- You confirm you hold the licences needed to provide your services and that everything you submit is accurate.
- When you register, you receive a **demo request** from a "demo bride" so you can learn how bookings work. It isn't a real booking.

## 2. Services and prices

- Service descriptions, photos and prices must be accurate and up to date, and the price shown must be the full amount you charge.
- Don't publish photos of brides or other people without their explicit consent.
- State your cancellation and refund policy in the service description.

## 3. Receiving payments

- Add correct payment methods in the real account holder's name. Payment methods can't be changed while a payment is pending, and changing them requires a verification code.
- Make sure the money has reached your account before tapping "I received the amount in my account", and respond to each receipt within 48 hours.
- You're responsible for issuing invoices and for your tax and legal obligations on the money you receive.

## 4. Honouring bookings

- Deliver the service at the confirmed time and as described.
- If you have to cancel a paid booking, you must refund the bride in full.
- Repeated cancellations, no-shows or proven complaints may lead to your services being hidden or your account suspended.

## 5. Fees

- Munyati is **free for service providers**: there's no subscription, no trial period and no commission, and we take nothing from the amounts brides pay you.
- Each account has limits on the number of active services, stores and photos, shown in the app. If you reach a limit, pause a service to add another.
- If we ever introduce fees, we'll tell you at least 30 days in advance and update these terms. Nothing will be charged without your agreement.

## 6. Reviews

Don't offer benefits in exchange for reviews or review yourself. You may reply to reviews politely. Your review of a bride is private: neither she nor the public sees it.

## 7. Contact

contact@munyati.co
$md$, updated_at = now()
where slug = 'provider-terms' and lang = 'en';

update public.cms_pages set body_markdown = $md$آخر تحديث: 28 نوفمبر 2026

تنطبق هذه الشروط على مقدّمات الخدمة بالإضافة إلى [الشروط والأحكام](https://munyati.co/terms).

## 1. الانضمام والموافقة

- تقدّمين طلب انضمام يتضمن بيانات النشاط والفئات والمدن ورقم السجل التجاري أو وثيقة العمل الحر.
- لا تظهر خدماتك للعرائس إلا بعد مراجعة فريق منيتي للطلب والموافقة عليه. لنا رفض أي طلب أو طلب مستندات إضافية.
- تقرّين بأن لديك التراخيص النظامية اللازمة لتقديم خدماتك، وبأن كل ما تقدّمينه صحيح.
- يصلك عند التسجيل **طلب تجريبي** من «عروس تجريبية» للتعرّف على طريقة العمل، وهو ليس حجزاً حقيقياً.

## 2. الخدمات والأسعار

- يجب أن تكون أوصاف الخدمات وصورها وأسعارها صحيحة ومحدّثة، وأن يكون السعر المعروض هو المبلغ الكامل المطلوب.
- لا تنشري صور عرائس أو أشخاص إلا بموافقتهم الصريحة.
- عليك توضيح سياسة الإلغاء والاسترداد في وصف الخدمة.

## 3. استلام المبالغ

- أضيفي طرق دفع صحيحة باسم صاحب الحساب الفعلي. لا يمكن تعديل طرق الدفع أثناء وجود دفعة معلّقة، ويتطلب تعديلها التحقق برمز.
- تأكّدي من وصول المبلغ إلى حسابك قبل الضغط على «تم استلام المبلغ في حسابي»، وردّي على الإيصال خلال 48 ساعة.
- أنتِ المسؤولة عن إصدار الفواتير وعن التزاماتك الضريبية والنظامية تجاه المبالغ التي تستلمينها.

## 4. الالتزام بالحجوزات

- قدّمي الخدمة في الموعد المؤكّد وكما هي موصوفة.
- إذا اضطررتِ لإلغاء حجز مدفوع فعليك إعادة المبلغ كاملاً للعروس.
- تكرار الإلغاء أو عدم الحضور أو الشكاوى المثبتة قد يؤدي إلى إخفاء خدماتك أو إيقاف حسابك.

## 5. الرسوم

- منيتي **مجانية لمقدّمات الخدمة**: لا اشتراك ولا فترة تجريبية ولا عمولة، ولا نأخذ شيئاً من المبالغ التي تدفعها لك العرائس.
- لكل حساب حدود لعدد الخدمات النشطة والمتاجر والصور، تظهر في التطبيق. إذا وصلتِ إلى الحد أوقفي خدمة لإضافة غيرها.
- إذا قرّرنا فرض رسوم مستقبلاً فسنبلغك قبل 30 يوماً على الأقل ونحدّث هذه الشروط، ولن يُخصم منك أي مبلغ دون موافقتك.

## 6. التقييمات

لا يجوز طلب تقييمات مقابل مزايا أو كتابة تقييمات لنفسك. يمكنك الرد على التقييمات بأسلوب لائق، وتقييمك للعروس خاص لا يظهر لها ولا للعموم.

## 7. التواصل

contact@munyati.co
$md$, updated_at = now()
where slug = 'provider-terms' and lang = 'ar';
