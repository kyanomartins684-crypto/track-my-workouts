import Foundation

/// Versioned legal copy shown at first launch and from Settings.
/// Update `currentVersion` whenever the text below changes in a material way.
public enum LegalDocuments {
    public static let currentVersion = "1.0"

    public static let ownerName = "Kyano Martins Guddens"
    public static let contactEmail = "kyanomartins684@gmail.com"
    public static let contactAddress = "Hengelo Straat 116, Almere, Netherlands"
    public static let country = "Netherlands"
    public static let effectiveDate = "22 December 2026"

    public enum Kind: String, CaseIterable, Identifiable, Sendable {
        case terms
        case privacy
        case healthDisclaimer

        public var id: String { rawValue }

        public var title: String {
            switch self {
            case .terms: return "Terms of Use"
            case .privacy: return "Privacy Policy"
            case .healthDisclaimer: return "Health Disclaimer"
            }
        }

        public var shortTitle: String {
            switch self {
            case .terms: return "Terms"
            case .privacy: return "Privacy"
            case .healthDisclaimer: return "Health"
            }
        }

        public var systemImage: String {
            switch self {
            case .terms: return "doc.text.fill"
            case .privacy: return "hand.raised.fill"
            case .healthDisclaimer: return "cross.case.fill"
            }
        }
    }

    public static func document(for kind: Kind) -> (title: String, body: String) {
        switch kind {
        case .terms: return ("Terms of Use", termsOfUse)
        case .privacy: return ("Privacy Policy", privacyPolicy)
        case .healthDisclaimer: return ("Health Disclaimer", healthDisclaimer)
        }
    }

    // MARK: - Terms of Use

    public static let termsOfUse: String = """
    TERMS OF USE
    Effective date: \(effectiveDate)

    These Terms of Use ("Terms") are an agreement between you and \(ownerName) ("we", "us", "our"), located in \(country). They govern your use of the Track My Workouts app for iPhone, Apple Watch and its widgets (the "App"). By ticking "I agree" or by continuing to use the App, you accept these Terms. If you do not agree, do not use the App.

    1. WHAT THE APP DOES
    Track My Workouts helps you plan, log and review strength and cardio workouts. It can read data from Apple Health (Apple Watch heart rate, heart rate variability, resting heart rate, sleep analysis, active energy and workouts) to calculate a recovery or "readiness" score, estimate training load, and show live heart-rate zones. It can save completed workouts back to Apple Health. Workout timers, set logging, rest timers, live activities and Apple Watch sync are optional features that depend on your device, watchOS and iOS versions. Subscriptions are sold through Apple and are also governed by Apple's Media Services Terms.

    2. NOT MEDICAL ADVICE
    The App, including readiness scores, heart-rate zones, training-load estimates, workout suggestions, set and rep targets, progression advice, form tips and rest-day suggestions, provides general fitness and wellness information only. It is not medical advice, diagnosis or treatment. It does not replace a doctor, physiotherapist, dietitian or other health professional. See the Health Disclaimer below, which forms part of these Terms.

    3. ELIGIBILITY AND AGE REQUIREMENTS
    You must be at least 16 years old to use the App and to accept these Terms, or have reached the age of digital consent in your country if that age is higher. If you are between 16 and the age of majority in your country, you must have permission from a parent or legal guardian to use the App. The App is not directed to children under 16. If you are under 18, have a parent or guardian supervise your training and do not use the App without their consent.

    4. YOUR RESPONSIBILITIES
    a) You are responsible for your own health and safety and for choosing exercises, weights, rest periods, progressions and training volumes that suit you.
    b) You agree to use the App only for lawful, personal, non-commercial purposes and to keep your device and Apple account secure.
    c) You agree not to reverse engineer, copy, resell, rent or misuse the App, or attempt to bypass subscription controls.
    d) You agree not to rely on the App where a medical professional, emergency service or physician should be involved.

    5. HEALTH, ALLERGY AND NUTRITION WARNINGS
    a) Never start, change or stop a medical treatment, medicine or diet based on the App. Do not delay seeking professional medical advice because of something the App shows or suggests.
    b) Allergy warning: any nutrition, meal, recipe or food information that the App shows or that you enter is a general reference only. Food products, ingredients, recipes and restaurant meals can contain or be prepared alongside allergens (including gluten, dairy, eggs, nuts, peanuts, soy, fish, shellfish, sesame and others). Always read product labels and ask about cross-contact. Do not rely on the App if you have a food allergy, intolerance, coeliac disease or other medical dietary condition.
    c) Nutrition warning: calorie, macro and micronutrient values are estimates that depend on portion sizes, brands and preparation. They are not a substitute for advice from a registered dietitian or doctor. Do not use the App for medically prescribed diets, eating-disorder treatment, pregnancy or lactation, or to set extreme calorie or fluid limits.
    d) Heart-rate data from Apple Watch is an estimate and may be unreliable during exercise, with poor fit, tattoos, cold skin or certain heart conditions (including irregular heart rhythm). Never use the App's heart-rate zones or readiness score as a substitute for a heart monitor used for medical purposes.

    6. ASSUMPTION OF RISK
    Exercise carries inherent risk, including muscle strain, joint injury, dizziness, fainting, abnormal heart rhythm, heart attack and, in rare cases, death. You use the App and follow or adapt any of its suggestions entirely at your own risk. By using the App you accept these risks voluntarily.

    7. LIMITATION OF LIABILITY
    To the fullest extent allowed by the laws of \(country):
    a) the App and its content are provided "as is" and "as available", without warranties of any kind, express or implied, including fitness for a particular purpose, accuracy, availability or freedom from errors;
    b) we are not liable for any direct, indirect, incidental, special, consequential or punitive damages, or for any loss of data, profits, or goodwill, or for any personal injury, illness, death or property damage, arising out of or connected with your use of, or inability to use, the App, even if we were advised of the possibility of such damages;
    c) we do not warrant that the App will always be available, error free, or that any data, score, estimate or suggestion is complete or accurate;
    d) nothing in these Terms excludes or limits liability that cannot be excluded or limited by law, such as liability for death or personal injury caused by our negligence, for fraud, or for your mandatory statutory rights. If you are a consumer you keep all mandatory consumer rights under the laws of your country of residence.

    8. INDEMNITY
    You agree to indemnify and hold us harmless from any claims, damages, liabilities and costs (including reasonable legal fees) that arise from your misuse of the App, your breach of these Terms, or your failure to follow the Health Disclaimer.

    9. SUBSCRIPTIONS AND PAYMENTS
    Subscriptions and lifetime purchases are processed by Apple through the App Store. Prices, billing, refunds, renewals and cancellation are handled by Apple under its terms. You can manage or cancel a subscription in your Apple ID settings. Deleting the App does not cancel a subscription.

    10. YOUR DATA AND THIRD-PARTY SERVICES
    Your use of Apple Health, iCloud and Apple Watch involves Apple's services and Apple's privacy terms. Apple Health and iCloud availability depend on your device, settings and Apple account. See the Privacy Policy for what the App reads, stores and shares.

    11. INTELLECTUAL PROPERTY
    The App, its design, text and exercise library are owned by \(ownerName) or its licensors and are protected by copyright and other laws. You receive a limited, personal, non-transferable, non-exclusive licence to use the App for your own training. All rights not expressly granted are reserved.

    12. CHANGES TO THE APP AND THESE TERMS
    We may update, change or discontinue features of the App. We may update these Terms from time to time. If we make a material change, we will update the effective date and ask you to accept the updated Terms in the App before you continue. If you do not accept the updated Terms, you must stop using the App.

    13. TERMINATION
    You may stop using the App at any time and delete it. We may suspend or end your access if you materially breach these Terms. Sections 2, 6, 7, 8 and 11 survive termination.

    14. GOVERNING LAW AND DISPUTES
    These Terms are governed by the laws of \(country), without regard to conflict-of-law rules. Courts in \(country) have non-exclusive jurisdiction over disputes, unless the consumer protection laws of your country of residence give you the right to bring a claim where you live. Mandatory consumer rights are not affected.

    15. NO WAIVER; SEVERABILITY; ENTIRE AGREEMENT
    If any part of these Terms is found unenforceable, the rest remains in force. Our failure to enforce a provision is not a waiver. These Terms, together with the Privacy Policy and Health Disclaimer, are the entire agreement between you and us about the App.

    16. CONTACT
    Questions about these Terms: \(ownerName), \(contactEmail), \(contactAddress), \(country).
    """

    // MARK: - Privacy Policy

    public static let privacyPolicy: String = """
    PRIVACY POLICY
    Effective date: \(effectiveDate)

    This Privacy Policy explains what Track My Workouts ("the App", "we", "us") does with your information. The App is provided by \(ownerName), \(country). Contact: \(contactEmail), \(contactAddress).

    SUMMARY
    The App has no user account, no sign-in, no advertising and no third-party analytics or tracking. Most data stays on your iPhone and Apple Watch. If you enable iCloud, your workout and routine data is stored in your private iCloud database under your Apple ID.

    1. INFORMATION THE APP READS FROM APPLE HEALTH
    With your permission, the App reads from Apple Health:
    • Heart rate and heart rate variability (HRV)
    • Resting heart rate and maximum heart rate estimates
    • Sleep analysis (sleep stages and duration)
    • Active energy burned
    • Completed workouts
    • Date of birth (used only to estimate your maximum heart rate)

    With your permission, the App writes to Apple Health:
    • Completed workouts and their active energy and heart rate samples

    You can review or withdraw these permissions at any time in the iPhone Health app (Sharing > Apps > Track My Workouts) or iOS Settings. If you withdraw them, features that depend on health data, such as readiness and heart-rate zones, will not work.

    2. INFORMATION STORED ON YOUR DEVICE AND IN YOUR ICLOUD
    The App stores on your device, and shares with its Apple Watch companion and widgets through an Apple App Group container:
    • Your routines, exercise logs, sets, reps, weights, RPE values and notes
    • Completed workout sessions, volume, heart-rate summaries and zone durations
    • Readiness scores and training-load history
    • Your preferences: weight unit, default rest timer, target weekly workouts, date of birth, training goal and experience level
    • Subscription status (tier, product identifier and expiration date) as reported by Apple StoreKit

    Workout and routine data is stored with Apple Core Data and, when iCloud sync is available, in your private CloudKit database (iCloud.com.trackmyworkouts.data). Only you can access your private database. We do not operate a server and cannot read your data.

    3. INFORMATION WE DO NOT COLLECT
    • No name, email address, phone number or postal address (unless you send them to us by email)
    • No contacts, photos, location, advertising identifiers or browsing history
    • No third-party analytics, advertising or crash-reporting SDKs
    • Health data is never used for advertising and is never sold

    4. WHY THE APP USES THIS INFORMATION
    • To show your workouts, logs, history, charts and personal records
    • To calculate readiness, recovery, training load, heart-rate zones and progression suggestions
    • To run timers, Live Activities, widgets and Apple Watch sync
    • To unlock features according to your subscription tier

    5. PURCHASES
    In-app purchases and subscriptions are processed by Apple. The App receives StoreKit product identifiers, purchase status and expiration dates. We do not receive your payment card or Apple ID details. Apple's handling of payment data is described in Apple's Privacy Policy.

    6. SHARING OF INFORMATION
    We do not sell, rent, trade or share your personal data. Data goes only to:
    • Apple Health and iCloud, with your permission, to provide the features above
    • Apple, to process purchases and subscriptions
    • Authorities, only where we are legally required to do so

    7. DATA RETENTION AND DELETION
    Your data remains on your device and in your iCloud until you delete it. You can delete routines and workouts in the App, delete the App to remove its local data, and remove the App's iCloud data in iOS Settings > Apple ID > iCloud > Manage Account Storage. Withdrawing Health access stops further reading and writing but does not delete data already saved in Apple Health.

    8. SECURITY AND DEVICE PROTECTION
    Health data on iPhone and Apple Watch is protected by iOS encryption and by your passcode and Face ID or Touch ID. iCloud data is encrypted in transit and at rest by Apple. If you lose your device, you should protect your Apple ID and device remotely.

    9. CHILDREN
    The App is not directed to children under 16. We do not knowingly collect personal data from children under 16. If you believe a child has used the App, contact us at \(contactEmail).

    10. YOUR RIGHTS
    Depending on the laws of \(country) (for example the GDPR or UK GDPR if you live in Europe or the United Kingdom, or other applicable consumer and privacy laws), you may have the right to access, correct, delete, restrict or object to the processing of your personal data, and to lodge a complaint with your data protection authority. Because the App is designed to store data locally and in your own iCloud, most requests can be handled directly in the App and in your Apple account. For anything else, contact \(ownerName) at \(contactEmail).

    11. INTERNATIONAL TRANSFERS
    We do not transfer your data ourselves. Apple may process iCloud and App Store data in countries other than yours, under Apple's privacy terms and safeguards.

    12. CHANGES TO THIS POLICY
    We may update this Privacy Policy. We will change the effective date and ask you to accept it in the App if the changes are material.

    13. CONTACT
    \(ownerName)
    \(contactEmail)
    \(contactAddress)
    \(country)
    """

    // MARK: - Health Disclaimer

    public static let healthDisclaimer: String = """
    HEALTH DISCLAIMER
    Effective date: \(effectiveDate)

    PLEASE READ THIS CAREFULLY. IT AFFECTS YOUR HEALTH AND SAFETY AND LIMITS OUR LIABILITY.

    1. NOT MEDICAL ADVICE
    Track My Workouts is a general fitness and logging tool. All content in the App, including readiness scores, recovery suggestions, heart-rate zones, training-load figures, workout programs, warm-up and cool-down suggestions, rest days, rest timers, form tips, set and rep targets, easier or harder exercise options and progression advice, is general information for healthy adults. It is not medical advice, diagnosis, treatment, prescription or a medical device, and it is not a substitute for consultation with a qualified doctor, physiotherapist, cardiologist, dietitian or other health professional.

    2. CONSULT A DOCTOR BEFORE YOU START
    Talk to a doctor before you start a new exercise program or change how hard you train, especially if you:
    • have a heart condition, high or low blood pressure, a pacemaker or an irregular heart rhythm
    • have diabetes, asthma, epilepsy, kidney or liver disease, or cancer
    • have an eating disorder or are pregnant, postpartum or breastfeeding
    • are recovering from surgery, an injury or a recent illness
    • are over 40, or have not exercised for a long time
    • take medicine that affects heart rate, blood pressure or blood sugar
    • have joint, back or bone problems or a history of falls or fainting

    3. STOP IF YOU FEEL PAIN OR WARNING SIGNS
    Stop exercising immediately and seek medical help if you feel:
    • chest pain, pressure, tightness or a feeling like heartburn that does not go away
    • pain spreading to your arm, jaw, neck or back
    • severe shortness of breath, wheezing or a fast or irregular heartbeat
    • dizziness, light-headedness, feeling faint or fainting
    • sharp or persistent joint pain, sudden muscle pain, a popping sound or a painful swelling
    • numbness or tingling, severe headache, confusion, pale or cold skin, or unusual nausea
    Call your local emergency number for chest pain, fainting or stroke-like symptoms. Do not continue the workout and do not "push through" pain.

    4. ASSUMPTION OF RISK AND USE AT YOUR OWN RISK
    Strength training, running, cycling, HIIT and exercise with equipment can cause serious injury or death. You use the App at your own risk. You are responsible for your warm-up, technique, weights, tempo, equipment, rest, hydration, environment, footwear and the way you adapt or ignore any suggestion in the App. The App cannot see you, cannot correct your form and cannot know your medical history.

    5. HEART RATE AND SENSOR ACCURACY
    Apple Watch heart rate, HRV, sleep, resting heart rate and active energy are estimates. Readings can be inaccurate or delayed (for example during heavy lifting, with a loose band, cold hands, tattoos or an irregular heartbeat). The App's heart-rate zones, readiness score and training load are estimates. Do not use them as a medical monitor or to diagnose or treat any condition.

    6. WARM-UP, COOL-DOWN, REST AND PROGRESSION
    The App suggests warm-ups, cool-downs, rest days, rest timers and gradual progression based on your selected experience level and goal. These are general suggestions. They may not fit your medical status, injury history, medication, age or equipment. Always start lighter than you think you need, increase load slowly, rest at least as long as you need, and take rest days when tired or in pain. Readiness scores and recovery suggestions can be wrong or based on incomplete data (for example when Health data, sleep tracking or your Apple Watch is not available).

    7. ALLERGY AND NUTRITION WARNINGS
    Any meal, recipe, calorie, macro, micronutrient or food information that the App displays or that you enter is an estimate for general guidance only. It is not a prescription diet. Food products can contain allergens and can be cross-contaminated with allergens during manufacture or preparation, including gluten, dairy, eggs, peanuts, tree nuts, soy, fish, shellfish, sesame, mustard, celery and sulphites. Always read labels, check ingredient lists and ask about cross-contact. If you have a food allergy, food intolerance, coeliac disease, diabetes, kidney disease or another condition that needs a special diet, or if you are pregnant, breastfeeding, under 18 or have a history of an eating disorder, do not rely on the App. Seek advice from a registered dietitian or doctor. Never use the App to set extreme calorie limits or to restrict food in a harmful way.

    8. AGE REQUIREMENTS
    The App is intended for adults aged 16 and over. Minors must have the permission and supervision of a parent or legal guardian. The App is not designed for children.

    9. LIMITATION OF LIABILITY
    To the fullest extent permitted by the law of \(country), \(ownerName) and the App are not liable for any injury, illness, harm, death, loss or damage that results from using or following information in the App, including from ignoring this disclaimer. Nothing in this disclaimer excludes or limits liability that cannot be excluded or limited by law (for example liability for death or personal injury caused by negligence, or your mandatory consumer rights).

    10. EMERGENCY
    The App is not an emergency service. In an emergency, call your local emergency number immediately.

    11. CONTACT
    Questions or concerns: \(ownerName), \(contactEmail), \(contactAddress), \(country).
    """
}
