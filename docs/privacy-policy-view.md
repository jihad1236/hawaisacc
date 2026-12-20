# PrivacyPolicyView Documentation

## 1. Overview
`PrivacyPolicyView` is the in-app **Privacy Policy** screen for the HYKX Flutter application. It presents a static, scrollable legal notice describing how user information is collected, used, shared, and protected.

- **View:** `lib/features/profile/screens/privacy_policy_view.dart`
- **Controller:** `lib/features/profile/controller/privacy_policy_controller.dart`
- **Route:** `AppRoute.getPrivacyPolicyScreen()` (`/privacyPolicyScreen`)

---

## 2. Architecture & State Management
- Uses **GetX** (`Get.put(PrivacyPolicyController())`) inside `PrivacyPolicyView.build`.
- **`PrivacyPolicyController`** (`lib/features/profile/controller/privacy_policy_controller.dart`):
  - `void onBack() => Get.back();` — pops the Privacy Policy screen and returns to the previous route (typically Profile).
- **Network / Storage:** None. All policy text is rendered statically from constants inside `PrivacyPolicyView`.

---

## 3. UI Structure
1. **Scaffold & SafeArea**:
   - Uses default theme scaffold background with `SafeArea` wrapping a vertical `Column`.
2. **Header (`_buildHeader`)**:
   - `Container(padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8))`
   - `Stack(alignment: Alignment.center)` containing:
     - Left-aligned `IconButton` (`Icons.chevron_left`, size `28`, `AppColors.blackColor`) calling `controller.onBack`.
     - Centered title `'Privacy Policy'` (`fontSize: 18`, `FontWeight.bold`, `AppColors.blackColor`).
3. **Scrollable Body**:
   - `Expanded` -> `SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 10, 16, 18))`
   - `Column(crossAxisAlignment: CrossAxisAlignment.start)` containing `_SectionTitle` and `_BodyText` widgets:
     - `_SectionTitle`: `fontSize: 16`, `FontWeight.w800`
     - `_BodyText`: `fontSize: 13.5`, `height: 1.45`, `color: Color(0xFF6F6F6F)`, `FontWeight.w400`

---

## 4. Policy Sections
1. **Privacy Policy (Introduction)**
   - Explains that the policy describes how user information is collected, used, and protected, and that using the app constitutes agreement.
2. **1. Information We Collect**
   - Account information (e.g., name, email)
   - Profile data provided by the user (e.g., photo, bio)
   - App usage information (e.g., screens viewed, feature interactions)
3. **2. How We Use Information**
   - Provide and improve app features
   - Personalize user experience
   - Communicate important updates
   - Maintain security and prevent fraud
4. **3. Sharing of Information**
   - Personal information is not sold; shared only when required to provide services, comply with legal obligations, or protect user rights and safety.
5. **4. Data Security**
   - Reasonable safeguards are used, noting that no Internet transmission or electronic storage is 100% secure.
6. **5. Your Choices**
   - Users can review or update profile details in Profile settings, log out, or request account deletion where available.
7. **6. Changes to This Policy**
   - Updates to the policy will be reflected on this screen.
8. **7. Contact Us**
   - Directs users to contact support for questions about the Privacy Policy.

---

## 5. Notes for Future Updates
- **Dark Mode Support:** `_buildHeader` uses `AppColors.blackColor` and `_BodyText` uses `Color(0xFF6F6F6F)`; consider adapting colors to `Theme.of(context).brightness` and matching the `#F6F9FE` / `#0A0F1A` palette used on other screens.
- **HYKX-Specific Disclosures:** Before App Store / Play Store submission, consider adding explicit HYKX support contact details, camera/equipment-scan image processing disclosure, and subscription/IAP billing privacy notes.
