# Store listing and declarations (draft)

Texts for Google Play and the App Store. Review them against the real feature set on release day:
only describe what works in the build you upload.

## Basics
- **App name:** YalaFix
- **Package / bundle id:** `com.yalafix.yalafix`
- **Category:** House & Home (or Lifestyle)
- **Languages:** Arabic (default), English
- **Privacy policy URL:** [public HTTPS link to PRIVACY_POLICY]
- **Support e-mail:** [address]

## English
**Short description (max 80):** Diagnose a home fault with AI and book a trusted technician.

**Full description:**
YalaFix helps you fix problems at home faster. Describe a fault in your own words, get an AI-assisted diagnosis,
see whether it is simple, complex or dangerous, and book a technician near you.

- AI diagnosis with clear steps and a safety warning for risky faults such as gas or electricity
- Technician profiles with ratings, prices, availability and distance
- Track your requests and chat with your technician
- Arabic and English, with full right-to-left support
- One-tap call to the civil-defence number when a fault is dangerous

Your data stays protected: sign-in tokens are kept in your phone's secure storage and all traffic uses HTTPS.

## العربية
**الوصف القصير (حتى 80 حرفاً):** شخّص أعطال منزلك بالذكاء الاصطناعي واحجز فنياً موثوقاً.

**الوصف الكامل:**
يساعدك YalaFix على إصلاح مشاكل المنزل بسرعة. صِف العطل بكلماتك، واحصل على تشخيص بمساعدة الذكاء الاصطناعي يبيّن إن كان بسيطاً أو معقداً أو خطيراً، ثم احجز فنياً قريباً منك.

- تشخيص بالذكاء الاصطناعي بخطوات واضحة وتحذير للأعطال الخطرة كالغاز والكهرباء
- ملفات الفنيين مع التقييم والأسعار والتوفر والمسافة
- تابع طلباتك وتواصل مع الفني
- عربي وإنجليزي مع دعم كامل للاتجاه من اليمين لليسار
- اتصال بضغطة واحدة بالدفاع المدني عند العطل الخطر

بياناتك محمية: تُحفظ رموز الدخول في التخزين الآمن لهاتفك وكل الاتصالات عبر HTTPS.

## Google Play: Data safety answers (verify before submitting)
| Question | Answer for the planned final scope |
|---|---|
| Collects data? | Yes |
| Data types | E-mail, name, address, approximate and precise location (optional), photos (optional), messages, request history |
| Shared with third parties? | Technicians you choose see request data. No advertising or analytics sharing. |
| Encrypted in transit? | Yes (HTTPS only, cleartext blocked) |
| Users can request deletion? | Yes (needs the delete-account endpoint, see BACKEND_REQUIREMENTS.md) |
| Data used for ads or tracking? | No |

## App Store: privacy "nutrition label"
Contact info (e-mail, name, address) and location, linked to the user, used for app functionality only. User content (photos, messages). Not used for tracking.

## Review notes (give the reviewers a way in)
Reviewers cannot create accounts until sign-up exists. Provide a **test customer account** (e-mail and password) in the
store's "App access / sign-in required" field. Mention that the diagnosis, requests and chat screens show sample data
until the backend endpoints are live, if that is still true for the build.

## Content rating hints
No violence, no user-generated public content, no gambling. The app shows safety guidance for gas and electrical faults.

## Assets checklist
- [ ] App icon 512x512 (Play) and 1024x1024 (App Store), from `assets/images/logo.png`
- [ ] Feature graphic 1024x500 (Play)
- [ ] 2 to 8 phone screenshots per language (see `docs/screenshots`)
- [ ] Privacy policy published and linked
- [ ] Test account for reviewers
