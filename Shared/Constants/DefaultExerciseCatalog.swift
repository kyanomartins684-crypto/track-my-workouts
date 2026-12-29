import Foundation

public enum DefaultExerciseCatalog: Sendable {
    private static let foundationExercises: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000001")!,
            name: "Barbell Back Squat",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings, .core],
            equipment: .barbell,
            defaultRestSeconds: 180,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 12,
            coachingFormCue: "Brace core, drive through mid-foot, keep torso tall as you descend.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000002")!,
            name: "Romanian Deadlift",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .upperBack, .forearms],
            equipment: .barbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 10,
            coachingFormCue: "Hinge at the hips, keep knees soft, stop before the lower back rounds.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000003")!,
            name: "Bench Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .shoulders],
            equipment: .barbell,
            defaultRestSeconds: 180,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 12,
            coachingFormCue: "Retract scapulae, plant feet, lower to mid-chest control.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000004")!,
            name: "Pull-Up",
            primaryMuscle: .lats,
            secondaryMuscles: [.upperBack, .biceps, .forearms],
            equipment: .pullUpBar,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 12,
            coachingFormCue: "Full hang at bottom, pull chest toward the bar without kipping.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000005")!,
            name: "Dumbbell Shoulder Press",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.triceps, .upperBack],
            equipment: .dumbbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 12,
            coachingFormCue: "Keep ribs down, press vertically, do not hyperextend the lower back.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000006")!,
            name: "Barbell Bent-Over Row",
            primaryMuscle: .upperBack,
            secondaryMuscles: [.lats, .biceps, .forearms],
            equipment: .barbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 12,
            coachingFormCue: "Hinge to parallel, pull to the lower ribcage, control the negative.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000007")!,
            name: "Goblet Squat",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .core],
            equipment: .dumbbell,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Heels down, elbows inside knees at the bottom, torso upright.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000008")!,
            name: "Plank",
            primaryMuscle: .core,
            secondaryMuscles: [.shoulders],
            equipment: .bodyweight,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 1,
            maximumRepTarget: 3,
            coachingFormCue: "Straight line from ankles to shoulders, squeeze glutes, breathe steadily.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000009")!,
            name: "Push-Up",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .shoulders, .core],
            equipment: .bodyweight,
            defaultRestSeconds: 60,
            isCompound: true,
            minimumRepTarget: 5,
            maximumRepTarget: 25,
            coachingFormCue: "Elbows tucked at 45 degrees, core tight, chest to fist height at bottom.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000010")!,
            name: "Dumbbell Lunge",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings, .core],
            equipment: .dumbbell,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Step far enough that front knee tracks over the toe, back knee nearly touches floor.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000011")!,
            name: "Kettlebell Swing",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .core, .cardiovascular],
            equipment: .kettlebell,
            defaultRestSeconds: 60,
            isCompound: true,
            minimumRepTarget: 10,
            maximumRepTarget: 25,
            coachingFormCue: "Hinge, snap hips, let the bell float to chest height; arms are ropes.",
            requiredTier: .free
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0001-0000-0000-000000000012")!,
            name: "Plank to Push-Up",
            primaryMuscle: .core,
            secondaryMuscles: [.chest, .shoulders, .triceps],
            equipment: .bodyweight,
            defaultRestSeconds: 60,
            isCompound: true,
            minimumRepTarget: 5,
            maximumRepTarget: 15,
            coachingFormCue: "Move one arm at a time into high plank, reverse with control.",
            requiredTier: .free
        )
    ]

    private static let proExercises: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000013")!,
            name: "Incline Dumbbell Press",
            primaryMuscle: .chest,
            secondaryMuscles: [.shoulders, .triceps],
            equipment: .dumbbell,
            defaultRestSeconds: 150,
            isCompound: true,
            minimumRepTarget: 4,
            maximumRepTarget: 12,
            coachingFormCue: "30 to 45-degree bench, lower to upper chest, press without clanging at top.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000014")!,
            name: "Lat Pulldown",
            primaryMuscle: .lats,
            secondaryMuscles: [.upperBack, .biceps, .forearms],
            equipment: .cableMachine,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Pull the bar to upper chest, squeeze lats, control the release.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000015")!,
            name: "Seated Dumbbell Curl",
            primaryMuscle: .biceps,
            secondaryMuscles: [.forearms],
            equipment: .dumbbell,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Keep elbows pinned to the bench, avoid swinging, squeeze at the top.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000016")!,
            name: "Triceps Rope Pushdown",
            primaryMuscle: .triceps,
            secondaryMuscles: [.forearms],
            equipment: .cableMachine,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 8,
            maximumRepTarget: 18,
            coachingFormCue: "Keep elbows glued to your sides, split the rope at the bottom.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000017")!,
            name: "Barbell Hip Thrust",
            primaryMuscle: .glutes,
            secondaryMuscles: [.hamstrings, .core],
            equipment: .barbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 5,
            maximumRepTarget: 15,
            coachingFormCue: "Chin tucked, drive through heels, pause at full hip extension.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000018")!,
            name: "Bulgarian Split Squat",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings, .core],
            equipment: .dumbbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 4,
            maximumRepTarget: 12,
            coachingFormCue: "Torso slightly forward for glutes, upright for quads; front knee tracks over toe.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000019")!,
            name: "Chest-Supported Row",
            primaryMuscle: .upperBack,
            secondaryMuscles: [.lats, .biceps],
            equipment: .plateLoadedMachine,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Set chest firmly against the pad, pull handles to lower ribs, no momentum.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000020")!,
            name: "Dumbbell Lateral Raise",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.forearms],
            equipment: .dumbbell,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 8,
            maximumRepTarget: 20,
            coachingFormCue: "Lead with elbows, stop when hands match shoulder height, lower slowly.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000021")!,
            name: "Cable Face Pull",
            primaryMuscle: .upperBack,
            secondaryMuscles: [.shoulders, .biceps],
            equipment: .cableMachine,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 10,
            maximumRepTarget: 20,
            coachingFormCue: "Pull toward the forehead, externally rotate the rear delts, keep upper back tight.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000022")!,
            name: "Hanging Knee Raise",
            primaryMuscle: .core,
            secondaryMuscles: [.lats, .forearms],
            equipment: .pullUpBar,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 8,
            maximumRepTarget: 20,
            coachingFormCue: "Avoid swinging, lift knees toward the chest, lower slowly.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000023")!,
            name: "Leg Extension",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [],
            equipment: .plateLoadedMachine,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 8,
            maximumRepTarget: 20,
            coachingFormCue: "Align knee with the machine axis, squeeze quads at full extension, no kicking.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000024")!,
            name: "Lying Leg Curl",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [],
            equipment: .plateLoadedMachine,
            defaultRestSeconds: 60,
            isCompound: false,
            minimumRepTarget: 8,
            maximumRepTarget: 20,
            coachingFormCue: "Achieve full flexion, control the weight on the eccentric.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000025")!,
            name: "Seated Cable Row",
            primaryMuscle: .upperBack,
            secondaryMuscles: [.lats, .biceps, .core],
            equipment: .cableMachine,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 15,
            coachingFormCue: "Chest up, pull to the abdomen, squeeze shoulder blades at the peak.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000026")!,
            name: "Dumbbell Step-Up",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings],
            equipment: .dumbbell,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 6,
            maximumRepTarget: 12,
            coachingFormCue: "Drive through the front heel, avoid pushing off the trailing foot.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000027")!,
            name: "Overhead Kettlebell Press",
            primaryMuscle: .shoulders,
            secondaryMuscles: [.triceps, .core],
            equipment: .kettlebell,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 4,
            maximumRepTarget: 12,
            coachingFormCue: "Lock the wrist neutral, punch overhead without arching, hold tall.",
            requiredTier: .pro
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0002-0000-0000-000000000028")!,
            name: "Kettlebell Clean",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .shoulders, .forearms, .core],
            equipment: .kettlebell,
            defaultRestSeconds: 90,
            isCompound: true,
            minimumRepTarget: 4,
            maximumRepTarget: 12,
            coachingFormCue: "Loose grip, punch under the kettlebell at the top, soft elbows.",
            requiredTier: .pro
        )
    ]

    private static let eliteExercises: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000029")!,
            name: "Power Clean",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.quadriceps, .glutes, .shoulders, .core],
            equipment: .barbell,
            defaultRestSeconds: 180,
            isCompound: true,
            minimumRepTarget: 1,
            maximumRepTarget: 6,
            coachingFormCue: "Explosive triple extension, pull under the bar fast, receive in a quarter squat.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000030")!,
            name: "Snatch-Grip Pull",
            primaryMuscle: .lats,
            secondaryMuscles: [.hamstrings, .glutes, .upperBack],
            equipment: .barbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 8,
            coachingFormCue: "Long arms start, violent hip extension, keep the bar close to the thighs.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000031")!,
            name: "Bulgarian Split Squat (Paused)",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings],
            equipment: .dumbbell,
            defaultRestSeconds: 150,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 8,
            coachingFormCue: "Two-second pause at the bottom, keep torso tall, explode up.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000032")!,
            name: "Tempo Bench Press (3-1-X)",
            primaryMuscle: .chest,
            secondaryMuscles: [.triceps, .shoulders],
            equipment: .barbell,
            defaultRestSeconds: 180,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 8,
            coachingFormCue: "Three-second lower, one-second pause, accelerate up with intent.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000033")!,
            name: "Trap Bar Deadlift",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.hamstrings, .glutes, .upperBack, .core],
            equipment: .barbell,
            defaultRestSeconds: 180,
            isCompound: true,
            minimumRepTarget: 2,
            maximumRepTarget: 6,
            coachingFormCue: "Upright torso, push the floor away, lock out with tall hips.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000034")!,
            name: "Deficit Romanian Deadlift",
            primaryMuscle: .hamstrings,
            secondaryMuscles: [.glutes, .upperBack, .forearms],
            equipment: .barbell,
            defaultRestSeconds: 150,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 8,
            coachingFormCue: "Stand on a small plate, reach farther, keep the bar path close.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000035")!,
            name: "Velocity Trap Bar Jump",
            primaryMuscle: .quadriceps,
            secondaryMuscles: [.glutes, .hamstrings],
            equipment: .barbell,
            defaultRestSeconds: 120,
            isCompound: true,
            minimumRepTarget: 3,
            maximumRepTarget: 6,
            coachingFormCue: "Light load, maximum intent, land softly with hips back.",
            requiredTier: .elite
        ),
        ExerciseDefinition(
            id: UUID(uuidString: "00000000-0003-0000-0000-000000000036")!,
            name: "Ruck March",
            primaryMuscle: .cardiovascular,
            secondaryMuscles: [.quadriceps, .glutes, .core, .upperBack],
            equipment: .bodyweight,
            defaultRestSeconds: 0,
            isCompound: true,
            minimumRepTarget: 1,
            maximumRepTarget: 1,
            coachingFormCue: "Pack loaded, posture tall, steady breathing, drive through the full distance.",
            requiredTier: .elite
        )
    ]

    private static let allExercises: [ExerciseDefinition] = {
        foundationExercises + proExercises + eliteExercises
    }()

    public static func allExercises(for tier: SubscriptionTier) -> [ExerciseDefinition] {
        allExercises.filter { exercise in
            switch tier {
            case .free:
                return exercise.requiredTier == .free
            case .pro:
                return exercise.requiredTier != .elite
            case .elite:
                return true
            }
        }
    }

    public static func exercises(for muscle: MuscleGroup, tier: SubscriptionTier) -> [ExerciseDefinition] {
        allExercises(for: tier).filter { $0.primaryMuscle == muscle }
    }

    public static func exercise(byID id: UUID, tier: SubscriptionTier) -> ExerciseDefinition? {
        allExercises(for: tier).first { $0.id == id }
    }

    public static let presetRoutines: [WorkoutRoutineTemplate] = [
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1001-0000-0000-000000000001")!,
            name: "Upper Body Hypertrophy & Push/Pull Power",
            subtitle: "Chest, back, shoulders and arms in a balanced 6-exercise session.",
            discipline: .strengthHypertrophy,
            estimatedDurationMinutes: 55,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000010")!,
                    exercise: foundationExercises[2],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 60, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 60, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 60, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 4, targetReps: 8, completedReps: 8, weightKg: 60, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000011")!,
                    exercise: foundationExercises[3],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 6, completedReps: 6, weightKg: 0, rpe: 0, isWarmup: true, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 4, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000012")!,
                    exercise: foundationExercises[4],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000013")!,
                    exercise: proExercises[2],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 10, completedReps: 10, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 10, completedReps: 10, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 10, completedReps: 10, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000014")!,
                    exercise: proExercises[3],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100A-0000-0000-000000000015")!,
                    exercise: foundationExercises[7],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 2, completedReps: 2, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 2, completedReps: 2, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                )
            ],
            requiredTier: .free,
            isSystemPreset: true
        ),
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1002-0000-0000-000000000002")!,
            name: "Lower Body Squat & Posterior Chain Foundation",
            subtitle: "Squat pattern, hinge, and unilateral legs for a complete foundation.",
            discipline: .strengthHypertrophy,
            estimatedDurationMinutes: 60,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000020")!,
                    exercise: foundationExercises[0],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 5, completedReps: 5, weightKg: 80, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 5, completedReps: 5, weightKg: 80, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 5, completedReps: 5, weightKg: 80, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 4, targetReps: 5, completedReps: 5, weightKg: 80, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000021")!,
                    exercise: foundationExercises[1],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 70, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 70, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 70, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000022")!,
                    exercise: proExercises[4],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000023")!,
                    exercise: proExercises[5],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 6, completedReps: 6, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 6, completedReps: 6, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 6, completedReps: 6, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000024")!,
                    exercise: foundationExercises[9],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 12, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100B-0000-0000-000000000025")!,
                    exercise: foundationExercises[6],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 10, completedReps: 10, weightKg: 24, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 10, completedReps: 10, weightKg: 24, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                )
            ],
            requiredTier: .free,
            isSystemPreset: true
        ),
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1003-0000-0000-000000000003")!,
            name: "Zone 2 Aerobic Base & Cardiac Efficiency Run",
            subtitle: "Steady conversational effort to build mitochondrial density and fat oxidation.",
            discipline: .zone2Endurance,
            estimatedDurationMinutes: 45,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100C-0000-0000-000000000030")!,
                    exercise: ExerciseDefinition(
                        id: UUID(uuidString: "00000000-9001-0000-0000-000000000001")!,
                        name: "Steady Zone 2 Run",
                        primaryMuscle: .cardiovascular,
                        secondaryMuscles: [.quadriceps, .hamstrings, .glutes],
                        equipment: .bodyweight,
                        defaultRestSeconds: 0,
                        isCompound: true,
                        minimumRepTarget: 1,
                        maximumRepTarget: 1,
                        coachingFormCue: "Maintain nasal breathing and a pace where you can hold a conversation.",
                        requiredTier: .free
                    ),
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 1, completedReps: 0, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: "Target 60 to 70% of max heart rate. Focus on form, posture, and breathing rhythm."
                )
            ],
            requiredTier: .free,
            isSystemPreset: true
        ),
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1004-0000-0000-000000000004")!,
            name: "Athletic Push / Pull / Legs — Mesocycle A",
            subtitle: "Periodized push-pull-legs structure for hypertrophy accumulation.",
            discipline: .strengthHypertrophy,
            estimatedDurationMinutes: 65,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000040")!,
                    exercise: proExercises[0],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 4, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000041")!,
                    exercise: proExercises[8],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000042")!,
                    exercise: proExercises[6],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000043")!,
                    exercise: eliteExercises[2],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 6, completedReps: 6, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 6, completedReps: 6, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 6, completedReps: 6, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000044")!,
                    exercise: proExercises[10],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 12, completedReps: 12, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100D-0000-0000-000000000045")!,
                    exercise: foundationExercises[8],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 15, completedReps: 15, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 15, completedReps: 15, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                )
            ],
            requiredTier: .pro,
            isSystemPreset: true
        ),
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1005-0000-0000-000000000005")!,
            name: "Metabolic HIIT Conditioning & Kettlebell Complex",
            subtitle: "Fast-paced intervals and kettlebell flows to drive metabolic demand.",
            discipline: .hiitMetabolic,
            estimatedDurationMinutes: 35,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100E-0000-0000-000000000050")!,
                    exercise: foundationExercises[10],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 15, completedReps: 15, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 15, completedReps: 15, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 15, completedReps: 15, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 4, targetReps: 15, completedReps: 15, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100E-0000-0000-000000000051")!,
                    exercise: proExercises[15],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 8, completedReps: 8, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100E-0000-0000-000000000052")!,
                    exercise: foundationExercises[10],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 20, completedReps: 20, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 20, completedReps: 20, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 20, completedReps: 20, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100E-0000-0000-000000000053")!,
                    exercise: foundationExercises[11],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 10, completedReps: 10, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 10, completedReps: 10, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 10, completedReps: 10, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100E-0000-0000-000000000054")!,
                    exercise: foundationExercises[10],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 30, completedReps: 30, weightKg: 16, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                )
            ],
            requiredTier: .pro,
            isSystemPreset: true
        ),
        WorkoutRoutineTemplate(
            id: UUID(uuidString: "00000000-1006-0000-0000-000000000006")!,
            name: "Elite Strength Peaking & Velocity Overload Protocol",
            subtitle: "Heavy low-rep strength work paired with velocity and overload work.",
            discipline: .powerStrength,
            estimatedDurationMinutes: 75,
            exercises: [
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000060")!,
                    exercise: eliteExercises[4],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 3, completedReps: 3, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 3, completedReps: 3, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 3, completedReps: 3, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000061")!,
                    exercise: eliteExercises[0],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 3, completedReps: 3, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 3, completedReps: 3, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 2, completedReps: 2, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000062")!,
                    exercise: eliteExercises[3],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000063")!,
                    exercise: eliteExercises[6],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 3, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000064")!,
                    exercise: eliteExercises[5],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                ),
                ExerciseLogBlock(
                    id: UUID(uuidString: "00000000-100F-0000-0000-000000000065")!,
                    exercise: eliteExercises[1],
                    sets: [
                        WorkoutSetEntry(id: UUID(), setNumber: 1, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil),
                        WorkoutSetEntry(id: UUID(), setNumber: 2, targetReps: 5, completedReps: 5, weightKg: 0, rpe: 0, isWarmup: false, isCompleted: false, completedAt: nil)
                    ],
                    aiProgressionRecommendation: nil,
                    userNotes: ""
                )
            ],
            requiredTier: .elite,
            isSystemPreset: true
        )
    ]
}
