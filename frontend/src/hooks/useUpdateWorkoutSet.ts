import { useMutation, useQueryClient } from "@tanstack/react-query";
import { workoutService } from "../services/workoutService";
import {
  type WorkoutResponse,
  type WorkoutSetRequest,
} from "../types/workoutTypes";

export function useUpdateWorkoutSet(workoutId: string) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({
      workoutExerciseId,
      workoutSetId,
      request,
    }: {
      workoutExerciseId: string;
      workoutSetId: string;
      request: WorkoutSetRequest;
    }) =>
      workoutService.updateSet(
        workoutId,
        workoutExerciseId,
        workoutSetId,
        request,
      ),
    scope: { id: `workout-${workoutId}` },
    onSuccess: (updatedSet) => {
      queryClient.setQueryData<WorkoutResponse>(
        ["workouts", workoutId],
        (workout) =>
          workout && {
            ...workout,
            workoutExercises: workout.workoutExercises.map((exercise) =>
              exercise.id !== updatedSet.workoutExerciseId
                ? exercise
                : {
                    ...exercise,
                    workoutSets: exercise.workoutSets.map((set) =>
                      set.id === updatedSet.id ? updatedSet : set,
                    ),
                  },
            ),
          },
      );
      return queryClient.invalidateQueries({ queryKey: ["workouts"] });
    },
  });
}
