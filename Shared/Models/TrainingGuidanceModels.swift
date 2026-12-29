import Foundation

// MARK: - Preferences

public enum TrainingGoal: String, Codable, CaseIterable, Sendable, Identifiable {
    case buildMuscle
    case getStronger
    case loseFat
    case generalFitness
    case endurance

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .buildMuscle: return "Build Muscle"
        case .getStronger: return "Get Stronger"
        case .loseFat: return "Lose Fat"
        case .generalFitness: return "General Fitness"
        case .endurance: return "Endurance"
        }
    }

    public var summary: String {
        switch self {
        case .buildMuscle: return "Moderate reps, shorter rests and a slow, steady load climb."
        case .getStronger: return "Heavier lifts, longer rests and small jumps in weight."
        case .loseFat: return "More work in less time, short rests and extra daily steps."
        case .generalFitness: return "Balanced strength and cardio with a simple weekly rhythm."
        case .endurance: return "Steady aerobic work with a controlled weekly volume rise."
        }
    }

    public var systemImage: String {
        switch self {
        case .buildMuscle: return "dumbbell.fill"
        case .getStronger: return "scalemass.fill"
        case .loseFat: return "flame.fill"
        case .generalFitness: return "heart.fill"
        case .endurance: return "figure.run"
        }
    }
}

public enum ExperienceLevel: String, Codable, CaseIterable, Sendable, Identifiable {
    case beginner
    case intermediate
    case advanced

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }

    public var summary: String {
        switch self {
        case .beginner: return "New to training or returning after a long break."
        case .intermediate: return "Training most weeks for six months or more."
        case .advanced: return "Several years of consistent, structured training."
        }
    }

    public var systemImage: String {
        switch self {
        case .beginner: return "1.circle.fill"
        case .intermediate: return "2.circle.fill"
        case .advanced: return "3.circle.fill"
        }
    }
}

// MARK: - Guidance models

public struct GuidanceItem: Hashable, Sendable, Identifiable {
    public let title: String
    public let detail: String

    public var id: String { title }

    public init(title: String, detail: String) {
        self.title = title
        self.detail = detail
    }
}

public struct ExerciseVariation: Hashable, Sendable {
    public let formTips: [String]
    public let easier: String
    public let harder: String

    public init(formTips: [String], easier: String, harder: String) {
        self.formTips = formTips
        self.easier = easier
        self.harder = harder
    }
}

public struct SessionGuidance: Sendable {
    public let warmUp: [GuidanceItem]
    public let coolDown: [GuidanceItem]
    public let restDayAdvice: String
    public let progressionAdvice: String
    public let restAdvice: String
    public let recommendedRestSeconds: Int
    public let shouldTakeRestDay: Bool
}

public struct ProgressionPlan: Hashable, Sendable {
    public let phaseTitle: String
    public let phaseDetail: String
    public let weeklyRule: String
}

// MARK: - Engine

public enum WorkoutGuidanceEngine {

    // MARK: Warm-ups

    public static func warmUp(for discipline: WorkoutDiscipline, level: ExperienceLevel, goal: TrainingGoal) -> [GuidanceItem] {
        let general: [GuidanceItem]
        switch discipline {
        case .strengthHypertrophy, .powerStrength:
            let minutes = level == .beginner ? 8 : (level == .intermediate ? 7 : 6)
            general = [
                GuidanceItem(title: "Easy raise", detail: "2–3 min of brisk walk, rowing or cycling until you feel warm."),
                GuidanceItem(title: "Mobility flow", detail: "Arm circles, leg swings, hip openers and bodyweight squats, 8–10 reps each."),
                GuidanceItem(title: "Ramp-up sets", detail: "\(minutes - 3) min: 1–2 light sets of your first exercise at 40% and 60% of your working weight.")
            ]
        case .hiitMetabolic:
            general = [
                GuidanceItem(title: "Easy raise", detail: "3 min of light jog or rowing to raise your heart rate slowly."),
                GuidanceItem(title: "Dynamic prep", detail: "Knee hugs, lunges with reach, side shuffles and arm swings, 30 s each."),
                GuidanceItem(title: "Rehearsal", detail: "2 min: 2 gentle rounds of the first movement at half speed.")
            ]
        case .zone2Endurance:
            general = [
                GuidanceItem(title: "Brisk walk", detail: "4–5 min of fast walking or very easy jogging."),
                GuidanceItem(title: "Running drills", detail: "Leg swings, ankle bounces and 3 × 20 s strides at relaxed speed."),
                GuidanceItem(title: "Settle in", detail: "Start the main effort 10–15 bpm below your Zone 2 target for the first 5 min.")
            ]
        case .thresholdCycling:
            general = [
                GuidanceItem(title: "Easy spin", detail: "6–8 min at low resistance with a relaxed cadence of 80–90 rpm."),
                GuidanceItem(title: "Build cadence", detail: "3 × 30 s fast, smooth spinning with light resistance."),
                GuidanceItem(title: "Open up", detail: "2 × 1 min at a moderate effort before the first hard interval.")
            ]
        case .mobilityRecovery:
            general = [
                GuidanceItem(title: "Breathe", detail: "5 slow nasal breaths with long exhales to relax before you move."),
                GuidanceItem(title: "Warm the joints", detail: "Cat-cow, shoulder rolls and slow ankle circles, 1 min each."),
                GuidanceItem(title: "Light pulse raise", detail: "2 min of easy walking or marching on the spot.")
            ]
        }
        if goal == .loseFat && (discipline == .strengthHypertrophy || discipline == .hiitMetabolic) {
            return general + [GuidanceItem(title: "Goal boost", detail: "Add 3 min of easy skipping or marching to raise energy use before you start.")]
        }
        if goal == .endurance && (discipline == .zone2Endurance || discipline == .thresholdCycling) {
            return general + [GuidanceItem(title: "Goal boost", detail: "Add 2 min of relaxed mobility for the calves, hips and lower back.")]
        }
        return general
    }

    // MARK: Cool-downs

    public static func coolDown(for discipline: WorkoutDiscipline, level: ExperienceLevel, goal: TrainingGoal) -> [GuidanceItem] {
        let general: [GuidanceItem]
        switch discipline {
        case .strengthHypertrophy, .powerStrength:
            general = [
                GuidanceItem(title: "Lower your heart rate", detail: "3–5 min of slow walking while you breathe through your nose."),
                GuidanceItem(title: "Stretch what worked", detail: "Hold a gentle stretch for 30 s per side on the muscles you trained."),
                GuidanceItem(title: "Log how you feel", detail: "Note any sore joint or tight area before you leave the gym.")
            ]
        case .hiitMetabolic:
            general = [
                GuidanceItem(title: "Walk it out", detail: "4–5 min of easy walking until your breathing is calm."),
                GuidanceItem(title: "Stretch", detail: "30 s each for calves, hip flexors, quads, chest and shoulders."),
                GuidanceItem(title: "Refuel", detail: "Drink water and eat a meal with protein and carbs within 1–2 hours.")
            ]
        case .zone2Endurance:
            general = [
                GuidanceItem(title: "Easy jog to walk", detail: "3–4 min of walking to bring your heart rate down."),
                GuidanceItem(title: "Leg stretch", detail: "Calves, hamstrings, quads and hip flexors, 30 s per side."),
                GuidanceItem(title: "Rehydrate", detail: "Drink water with a little salt if you sweated a lot.")
            ]
        case .thresholdCycling:
            general = [
                GuidanceItem(title: "Easy spin", detail: "5 min at very low resistance to flush the legs."),
                GuidanceItem(title: "Stretch", detail: "Quads, hamstrings, calves, glutes and lower back, 30 s per side."),
                GuidanceItem(title: "Refuel", detail: "Water and a meal with carbs and protein within 1–2 hours.")
            ]
        case .mobilityRecovery:
            general = [
                GuidanceItem(title: "Slow breathing", detail: "1–2 min of box breathing or long exhales to finish."),
                GuidanceItem(title: "Hold gentle stretches", detail: "30–45 s on any tight area, never into sharp pain."),
                GuidanceItem(title: "Hydrate", detail: "Drink a glass of water and rest for a few minutes.")
            ]
        }
        if goal == .buildMuscle {
            return general + [GuidanceItem(title: "Goal boost", detail: "Add a protein-rich meal or snack within 2 hours to support muscle repair.")]
        }
        if goal == .getStronger {
            return general + [GuidanceItem(title: "Goal boost", detail: "Write down your top set weight and reps while they are fresh in your mind.")]
        }
        return general
    }

    // MARK: Session guidance

    public static func sessionGuidance(
        for routine: WorkoutRoutineTemplate?,
        discipline: WorkoutDiscipline,
        level: ExperienceLevel,
        goal: TrainingGoal,
        weeklySessionsLast7Days: Int,
        targetWeeklyWorkouts: Int
    ) -> SessionGuidance {
        let restDayNeeded = weeklySessionsLast7Days >= max(1, targetWeeklyWorkouts)
        let restDayAdvice: String
        if restDayNeeded {
            restDayAdvice = "You have reached your weekly target of \(targetWeeklyWorkouts) workouts. Take a rest day or do light mobility instead."
        } else {
            switch level {
            case .beginner:
                restDayAdvice = "Rest 1–2 days between strength sessions. Aim for \(targetWeeklyWorkouts) workouts this week, with at least one full rest day."
            case .intermediate:
                restDayAdvice = "Plan at least 1–2 rest days each week. Keep hard sessions for the same muscle group 48 hours apart."
            case .advanced:
                restDayAdvice = "Schedule rest days around your hardest sessions. At least one full rest day each week helps recovery."
            }
        }
        let restSeconds = recommendedRestSeconds(goal: goal, level: level, discipline: discipline)
        return SessionGuidance(
            warmUp: warmUp(for: discipline, level: level, goal: goal),
            coolDown: coolDown(for: discipline, level: level, goal: goal),
            restDayAdvice: restDayAdvice,
            progressionAdvice: progressionPlan(level: level, goal: goal).weeklyRule,
            restAdvice: restAdviceText(seconds: restSeconds, goal: goal),
            recommendedRestSeconds: restSeconds,
            shouldTakeRestDay: restDayNeeded
        )
    }

    // MARK: Rest timers

    public static func recommendedRestSeconds(goal: TrainingGoal, level: ExperienceLevel, discipline: WorkoutDiscipline) -> Int {
        let base: Int
        switch discipline {
        case .strengthHypertrophy, .powerStrength:
            base = 120
        case .hiitMetabolic:
            base = 60
        case .mobilityRecovery:
            base = 30
        case .zone2Endurance, .thresholdCycling:
            base = 60
        }
        let goalFactor: Double
        switch goal {
        case .buildMuscle: goalFactor = 0.85
        case .getStronger: goalFactor = 1.25
        case .loseFat: goalFactor = 0.7
        case .generalFitness: goalFactor = 1.0
        case .endurance: goalFactor = 0.8
        }
        let levelFactor: Double
        switch level {
        case .beginner: levelFactor = 1.15
        case .intermediate: levelFactor = 1.0
        case .advanced: levelFactor = 0.95
        }
        let raw = Double(base) * goalFactor * levelFactor
        let rounded = Int((raw / 15.0).rounded() * 15.0)
        return max(30, min(300, rounded))
    }

    /// Scales an exercise's own rest time for the user's goal and level, clamped to a safe range.
    public static func adjustedRestSeconds(base: Int, goal: TrainingGoal, level: ExperienceLevel) -> Int {
        guard base > 0 else { return 0 }
        let goalFactor: Double
        switch goal {
        case .buildMuscle: goalFactor = 0.9
        case .getStronger: goalFactor = 1.2
        case .loseFat: goalFactor = 0.75
        case .generalFitness: goalFactor = 1.0
        case .endurance: goalFactor = 0.85
        }
        let levelFactor: Double
        switch level {
        case .beginner: levelFactor = 1.15
        case .intermediate: levelFactor = 1.0
        case .advanced: levelFactor = 0.95
        }
        let raw = Double(base) * goalFactor * levelFactor
        let rounded = Int((raw / 15.0).rounded() * 15.0)
        return max(30, min(300, rounded))
    }

    public static func restAdviceText(seconds: Int, goal: TrainingGoal) -> String {
        let base = "Rest about \(FormattingExtensions.formattedDurationPlateau(seconds: Double(seconds))) between hard sets. Breathe deeply and let your heart rate settle."
        switch goal {
        case .getStronger:
            return base + " Take the full rest before your next heavy set."
        case .loseFat:
            return base + " Keep the rest strict so your heart rate stays up."
        case .buildMuscle:
            return base + " Use the rest to focus on your next set."
        case .generalFitness:
            return base
        case .endurance:
            return base + " Short rests keep the aerobic load steady."
        }
    }

    // MARK: Progression

    public static func progressionPlan(level: ExperienceLevel, goal: TrainingGoal) -> ProgressionPlan {
        switch level {
        case .beginner:
            let rule: String
            switch goal {
            case .getStronger:
                rule = "Weeks 1–2: learn the movement with 2 sets. Weeks 3–4: add a set. Then add 2.5 kg only when all sets are clean."
            case .buildMuscle:
                rule = "Add 1 rep per set each week until you reach the top of the rep range, then add the smallest weight jump."
            case .loseFat:
                rule = "Keep weights light and focus on clean reps and short rests. Add a few reps each week."
            case .endurance:
                rule = "Add 5–10 min of easy work each week, never more than 10%."
            case .generalFitness:
                rule = "Add 1 rep per set each week. Move up in weight only when you can do all sets with good form."
            }
            return ProgressionPlan(phaseTitle: "Foundation (weeks 1–4)", phaseDetail: "Learn the technique, keep loads light to moderate and finish every set feeling you could do 2–3 more reps.", weeklyRule: rule)
        case .intermediate:
            let rule: String
            switch goal {
            case .getStronger:
                rule = "Add 2.5–5 kg to a lift each week while you stay at 5–8 reps. Deload 20% every 4–6 weeks."
            case .buildMuscle:
                rule = "Work in the 8–12 range. When you hit the top of the range on all sets, add the smallest weight jump."
            case .loseFat:
                rule = "Keep rest short and add 1 set per exercise every 2 weeks, up to a maximum of 4 sets."
            case .endurance:
                rule = "Add 5–10% to your weekly easy volume, and keep one shorter hard session."
            case .generalFitness:
                rule = "Add 1 rep per set each week, then increase weight by 2.5–5 kg when you reach the top of the range."
            }
            return ProgressionPlan(phaseTitle: "Build (weeks 1–6)", phaseDetail: "Train close to your rep-range limits and add a little work each week. Deload when your readiness stays low.", weeklyRule: rule)
        case .advanced:
            let rule: String
            switch goal {
            case .getStronger:
                rule = "Use 3–6 rep top sets, add 2.5–5 kg each week, and deload every 4 weeks."
            case .buildMuscle:
                rule = "Use 6–12 reps, add weight or reps weekly, and rotate volume phases every 4–6 weeks."
            case .loseFat:
                rule = "Keep density high. Add a set every 2 weeks, or cut rest by 10 s, then deload."
            case .endurance:
                rule = "Use a 3:1 build and recovery cycle and cap weekly volume rises at 10%."
            case .generalFitness:
                rule = "Rotate focus every 4 weeks and change one variable at a time."
            }
            return ProgressionPlan(phaseTitle: "Performance (4-week blocks)", phaseDetail: "Plan your volume, deload every 4th week and adjust based on readiness and how your joints feel.", weeklyRule: rule)
        }
    }

    /// A progression phase name based on how many sessions the user has completed.
    public static func progressionPhaseTitle(completedSessions: Int, level: ExperienceLevel) -> String {
        let weeks = max(0, completedSessions) / 3
        switch level {
        case .beginner:
            if weeks < 4 { return "Foundation week \(min(weeks + 1, 4)) of 4" }
            return "Consolidation"
        case .intermediate:
            return "Build block \(weeks / 6 + 1)"
        case .advanced:
            return "Performance block \(weeks / 4 + 1)"
        }
    }

    // MARK: Exercise form tips and easier / harder options

    private static let curatedVariations: [String: ExerciseVariation] = [
        "Barbell Back Squat": ExerciseVariation(
            formTips: ["Brace your core before you move.", "Push through the middle of your foot.", "Keep your chest tall and knees in line with your toes."],
            easier: "Do a Goblet Squat with a light dumbbell, or squat to a box.",
            harder: "Add weight slowly or pause for 2 seconds at the bottom."
        ),
        "Romanian Deadlift": ExerciseVariation(
            formTips: ["Push your hips back, not your knees.", "Keep the bar close to your legs.", "Stop before your lower back rounds."],
            easier: "Use a light pair of dumbbells and reduce the range.",
            harder: "Add weight or use a 3-second lowering phase."
        ),
        "Bench Press": ExerciseVariation(
            formTips: ["Squeeze your shoulder blades and keep them down.", "Plant your feet and press in a small arc.", "Lower the bar to mid-chest with control."],
            easier: "Use dumbbells or a Push-Up, with a lighter load.",
            harder: "Add weight, or add a 1-second pause on the chest."
        ),
        "Pull-Up": ExerciseVariation(
            formTips: ["Start from a full hang.", "Pull your chest toward the bar.", "Do not swing or kick."],
            easier: "Use an assisted machine, a band, or slow negatives.",
            harder: "Add weight or pause for 1 second at the top."
        ),
        "Dumbbell Shoulder Press": ExerciseVariation(
            formTips: ["Keep your ribs down.", "Press straight up.", "Do not arch your lower back."],
            easier: "Sit with back support and use lighter dumbbells.",
            harder: "Add weight or press one arm at a time."
        ),
        "Barbell Bent-Over Row": ExerciseVariation(
            formTips: ["Hinge until your torso is near parallel.", "Pull the bar to your lower ribcage.", "Lower the bar slowly."],
            easier: "Use a chest-supported row or lighter dumbbells.",
            harder: "Add weight or pause at the top for 1 second."
        ),
        "Goblet Squat": ExerciseVariation(
            formTips: ["Keep your heels down.", "Keep your elbows inside your knees at the bottom.", "Keep your torso upright."],
            easier: "Squat to a bench or box with a lighter weight.",
            harder: "Add weight or slow down the lowering phase."
        ),
        "Plank": ExerciseVariation(
            formTips: ["Make a straight line from ankles to shoulders.", "Squeeze your glutes.", "Breathe steadily."],
            easier: "Do the plank from your knees, or hold a shorter time.",
            harder: "Hold longer or raise one arm at a time."
        ),
        "Push-Up": ExerciseVariation(
            formTips: ["Tuck your elbows to about 45 degrees.", "Keep your core tight.", "Lower your chest to fist height."],
            easier: "Do the push-up on a bench, a wall or your knees.",
            harder: "Put your feet on a step or add a slow lowering phase."
        ),
        "Dumbbell Lunge": ExerciseVariation(
            formTips: ["Step far enough for your front knee to track over your toe.", "Lower your back knee toward the floor.", "Keep your torso tall."],
            easier: "Do a split squat while holding a rail, with no weight.",
            harder: "Add dumbbells or use a rear-foot-elevated split squat."
        ),
        "Kettlebell Swing": ExerciseVariation(
            formTips: ["Hinge at the hips.", "Snap your hips forward.", "Let the bell float to chest height."],
            easier: "Do a light kettlebell deadlift or hip hinge drill.",
            harder: "Add weight or add short pauses at the top."
        ),
        "Plank to Push-Up": ExerciseVariation(
            formTips: ["Move one arm at a time.", "Keep your hips level.", "Move slowly."],
            easier: "Do it from your knees.",
            harder: "Do it from your toes or add a shoulder tap."
        ),
        "Incline Dumbbell Press": ExerciseVariation(
            formTips: ["Set the bench to 30–45 degrees.", "Lower to your upper chest.", "Press up without clanging the dumbbells."],
            easier: "Lower the incline or use lighter dumbbells.",
            harder: "Add weight or slow the lowering phase."
        ),
        "Lat Pulldown": ExerciseVariation(
            formTips: ["Pull the bar to your upper chest.", "Squeeze your lats.", "Control the bar on the way back up."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause at your chest for 1 second."
        ),
        "Seated Dumbbell Curl": ExerciseVariation(
            formTips: ["Keep your elbows near your side.", "Do not swing your body.", "Squeeze at the top."],
            easier: "Use lighter dumbbells.",
            harder: "Add weight or slow the lowering phase."
        ),
        "Triceps Rope Pushdown": ExerciseVariation(
            formTips: ["Keep your elbows at your sides.", "Split the rope at the bottom.", "Control the return."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause for 1 second at the bottom."
        ),
        "Barbell Hip Thrust": ExerciseVariation(
            formTips: ["Tuck your chin.", "Drive through your heels.", "Pause at full hip extension."],
            easier: "Do a glute bridge on the floor with no weight.",
            harder: "Add weight or pause for 2 seconds at the top."
        ),
        "Bulgarian Split Squat": ExerciseVariation(
            formTips: ["Lean slightly forward for glutes, stay tall for quads.", "Track your front knee over your toe.", "Keep your front heel down."],
            easier: "Use a split squat with no weight and hold a rail.",
            harder: "Add dumbbells or slow the lowering phase."
        ),
        "Chest-Supported Row": ExerciseVariation(
            formTips: ["Set your chest firmly on the pad.", "Pull the handles to your lower ribs.", "Do not use momentum."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause for 1 second at the top."
        ),
        "Dumbbell Lateral Raise": ExerciseVariation(
            formTips: ["Lead with your elbows.", "Stop at shoulder height.", "Lower slowly."],
            easier: "Use lighter weight or do them seated.",
            harder: "Add weight or slow the lowering phase."
        ),
        "Cable Face Pull": ExerciseVariation(
            formTips: ["Pull toward your forehead.", "Rotate your hands outward at the end.", "Keep your upper back tight."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause for 1 second at the end."
        ),
        "Hanging Knee Raise": ExerciseVariation(
            formTips: ["Avoid swinging.", "Lift your knees toward your chest.", "Lower slowly."],
            easier: "Do a lying leg raise or knee tuck on a bench.",
            harder: "Add a slow lowering phase or use straight legs."
        ),
        "Leg Extension": ExerciseVariation(
            formTips: ["Line your knee up with the machine axis.", "Squeeze your quads at full extension.", "Do not kick."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause for 1 second at full extension."
        ),
        "Lying Leg Curl": ExerciseVariation(
            formTips: ["Flex fully.", "Control the weight on the way back.", "Keep your hips on the pad."],
            easier: "Use lighter weight.",
            harder: "Add weight or slow the lowering phase."
        ),
        "Seated Cable Row": ExerciseVariation(
            formTips: ["Keep your chest up.", "Pull to your abdomen.", "Squeeze your shoulder blades at the peak."],
            easier: "Use lighter weight.",
            harder: "Add weight or pause for 1 second at the peak."
        ),
        "Dumbbell Step-Up": ExerciseVariation(
            formTips: ["Drive through your front heel.", "Do not push off your back foot.", "Use a low, stable step."],
            easier: "Use a lower step with no weight.",
            harder: "Add dumbbells or use a higher step."
        ),
        "Overhead Kettlebell Press": ExerciseVariation(
            formTips: ["Keep your wrist neutral.", "Press overhead without arching.", "Stand tall."],
            easier: "Use a lighter kettlebell or press one arm at a time.",
            harder: "Add weight or press with a pause at the top."
        ),
        "Kettlebell Clean": ExerciseVariation(
            formTips: ["Keep your grip loose.", "Punch under the bell at the top.", "Keep your elbows soft."],
            easier: "Practice the swing first with a lighter bell.",
            harder: "Add weight or do double cleans."
        )
    ]

    public static func exerciseGuidance(for exercise: ExerciseDefinition, level: ExperienceLevel) -> ExerciseVariation {
        if let curated = curatedVariations[exercise.name] {
            if level == .beginner {
                return ExerciseVariation(
                    formTips: [exercise.coachingFormCue] + curated.formTips.prefix(2),
                    easier: curated.easier,
                    harder: curated.harder
                )
            }
            return curated
        }
        let baseTips = [exercise.coachingFormCue]
        let easier: String
        let harder: String
        switch exercise.equipment {
        case .barbell, .plateLoadedMachine, .cableMachine:
            easier = "Use a lighter weight and focus on clean reps."
            harder = "Add a small amount of weight or slow the lowering phase."
        case .dumbbell, .kettlebell:
            easier = "Use a lighter weight or do fewer reps."
            harder = "Add weight or add 1–2 reps per set."
        case .pullUpBar, .bodyweight:
            easier = "Reduce the range of motion or support some of your body weight."
            harder = "Add reps, slow the lowering phase, or add a pause."
        case .cardioErgometer:
            easier = "Lower the resistance or shorten the interval."
            harder = "Raise the resistance or lengthen the interval."
        }
        return ExerciseVariation(formTips: baseTips, easier: easier, harder: harder)
    }
}
