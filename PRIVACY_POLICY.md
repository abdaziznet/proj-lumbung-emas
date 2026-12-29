# Privacy Policy - LumbungEmas

**Effective Date:** March 2026  
**Last Updated:** March 2026

---

## 1. INTRODUCTION

LumbungEmas ("We", "Us", "Our" or "App") adalah aplikasi mobile untuk manajemen portfolio logam mulia (emas & perak) dengan tracking keuntungan & kerugian real-time. Privacy policy ini menjelaskan bagaimana kami mengumpulkan, menggunakan, dan melindungi data Anda.

---

## 2. DATA WE COLLECT

### 2.1 Account & Authentication Data
Ketika Anda sign-in menggunakan Google Sign-In, kami menerima:
- Email address
- Display name
- Profile picture URL
- Google account ID

**Purpose:** Untuk identifikasi pengguna & personalisasi pengalaman

### 2.2 Portfolio Data
Data portfolio disimpan dalam database SQLite lokal di perangkat ini dan dipisahkan berdasarkan UID Firebase:
- Asset details (gram, harga beli, tanggal beli)
- Transaction history
- Brand information (Antam, UBS, EmasKu, dll)
- Price data

Data lokal tidak tersinkron ke perangkat lain. Data dapat hilang saat aplikasi dihapus atau data aplikasi dibersihkan. Logout mempertahankan data lokal akun di perangkat. Anda dapat menghapus data akun aktif dari menu Pengaturan. Database memakai sandbox penyimpanan aplikasi pada sistem operasi; aplikasi tidak mengaktifkan enkripsi database SQLite tersendiri.

**Purpose:** Untuk menghitung profit/loss & analytics

### 2.3 Price Data
Kami mengumpulkan harga logam mulia untuk perhitungan:
- Daily buy & sell prices
- Metal type (gold/silver)
- Brand information

**Purpose:** Untuk kalkulasi real-time portfolio value

### 2.4 Technical Data
- Device type & OS version
- App version & crash logs (jika aktif)
- Notification tokens
- Usage analytics (opsional)

**Purpose:** Untuk improve app stability & performance

### 2.5 Data Kami TIDAK Kumpulkan
- ❌ Location data
- ❌ Contacts atau address book
- ❌ Photos/media (tanpa permission)
- ❌ Biometric data
- ❌ Payment information

---

## 3. HOW WE USE YOUR DATA

| Data | Purpose | Legal Basis |
|------|---------|------------|
| Email & Profile | Authentication & user identification | Contractual necessity |
| Portfolio Data | Calculate P&L & analytics | Contractual necessity |
| Price Data | Real-time valuation | Service provision |
| Device ID | Debugging & crash reporting | Legitimate interest |
| Notification tokens | Send price alerts (dengan consent) | Consent |

---

## 4. DATA STORAGE & SECURITY

### Storage Location
- **Authentication:** Firebase (Google Cloud)
- **Portfolio Data:** SQLite (local device storage, scoped by Firebase UID)
- **Pricing:** SQLite (local device storage); provider prices are retrieved from the configured REST API

### Security Measures
- SSL/TLS encryption for all API calls
- OAuth 2.0 untuk authentication
- App-private device storage; no separate SQLCipher database encryption is enabled
- No passwords stored (Google Sign-In only)
- HTTPS untuk semua external connections

### Data Retention
- Authentication data: Retained saat account aktif
- Portfolio data: retained locally until you delete it, clear app data, or uninstall
- Device data: deleted saat uninstall atau clear app data
- Crash logs: Retained max 30 hari

---

## 5. THIRD-PARTY SERVICES

### 5.1 Firebase (Google Cloud)
- **What:** Authentication & crash reporting
- **Data shared:** Email, profile info, crash logs
- **Privacy:** https://firebase.google.com/support/privacy
- **Terms:** https://firebase.google.com/support/guides

### 5.2 Google Sign-In
- **What:** OAuth authentication service
- **Data shared:** Email, name, profile picture
- **Privacy:** https://policies.google.com/privacy

### 5.3 Google Play Services
- **What:** App updates & push notifications
- **Privacy:** https://policies.google.com/privacy

---

## 6. DATA SHARING

**Kami TIDAK pernah share data Anda dengan:**
- ❌ Advertisers
- ❌ Data brokers
- ❌ Third-party analytics (none configured)
- ❌ Social media platforms
- ❌ Government (except legal requirement)

**Data Anda ONLY accessed by:**
- ✅ You (via the app and device settings)
- ✅ Google/Firebase (for authentication)
- ✅ Firebase (for crash reporting - anonymized)

---

## 7. YOUR DATA RIGHTS

### Rights You Have
1. **Access:** Minta salinan data Anda
2. **Correction:** Update informasi yang tidak akurat
3. **Deletion:** Request data dihapus
4. **Portability:** Export data dalam format standard
5. **Opt-out:** Unsubscribe dari notifications

### How to Exercise Rights
Email: [your-support-email@domain.com]  
Subject: "Data Request - [Your Google Email]"

Include:
- Your Google account email
- Type of request (access/delete/export)
- Any additional details

Response time: Within 14 days

---

## 8. CHILDREN'S PRIVACY

LumbungEmas tidak dirancang untuk users dibawah 13 tahun. Kami tidak secara sengaja mengumpulkan data dari children < 13 tahun.

Jika kami aware child < 13 year provided data, kami akan:
1. Delete data immediately
2. Terminate child's account
3. Notify parent/guardian

---

## 9. GDPR COMPLIANCE (EU Users)

**Legal Basis untuk data processing:**
- Contractual necessity (authentication & service)
- Legitimate interest (improve service)
- Consent (notifications & analytics)

**Your GDPR Rights:**
- Right to access
- Right to rectification
- Right to erasure ("right to be forgotten")
- Right to restrict processing
- Right to data portability
- Right to object
- Right to withdraw consent

**Data Protection Officer:** N/A (Startup status)

**Data Transfer:** Data mungkin transferred ke US (via Firebase). Perjanjian: Standard Contractual Clauses

---

## 10. CALIFORNIA PRIVACY RIGHTS (CCPA)

Jika Anda resident California, Anda punya rights untuk:
- Know apa personal information dikumpulkan
- Know apakah personal information dijual/disclosed
- Delete personal information (dengan exceptions)
- Opt-out dari sale/sharing
- Non-discrimination untuk exercise rights

---

## 11. UPDATES & CHANGES

Kami mungkin update privacy policy untuk:
- Reflect changes dalam practices
- Comply dengan regulations
- Improve clarity

Significant changes akan dikomunikasikan via:
- In-app notification
- Email (jika email terdaftar)
- Updates di policy ini

---

## 12. CONTACT US

**Privacy inquiries:**  
Email: support@lumbungemas.app  
Response time: 5-7 business days

---

## 13. COMPLIANCE & CERTIFICATIONS

✅ GDPR Compliant  
✅ CCPA Compliant (for CA residents)  
✅ Google Play Store Policies Compliant  
✅ Firebase Terms Compliant  

---

---

## SUMMARY (TLDR)

| Question | Answer |
|----------|--------|
| Apa data yang dikumpulkan? | Email, portfolio lokal pada perangkat, dan harga logam |
| Bagaimana digunakan? | Authenticate user & calculate P&L |
| Siapa yang see data saya? | Hanya Anda, Google, Firebase |
| Privacy policy siapa yang apply? | Policy ini + Google Policies |
| Bisa delete data? | Ya, request via email |
| Ada advertising? | Tidak |
| Aman? | Ya, SSL + OAuth + local encryption |

---

**Version:** 1.0  
**Language:** Indonesian & English  
**For:** LumbungEmas v1.0+
