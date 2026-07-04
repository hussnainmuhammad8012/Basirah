/// Riverpod providers wiring the urge timer feature together.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/urge_timer_repository_impl.dart';
import '../../domain/entities/grounding_note.dart';
import '../../domain/repositories/urge_timer_repository.dart';
import '../../domain/usecases/complete_urge_timer_session_usecase.dart';
import '../../domain/usecases/manage_grounding_notes_usecase.dart';
import '../../domain/usecases/start_urge_timer_session_usecase.dart';

final Provider<UrgeTimerRepository> urgeTimerRepositoryProvider = Provider<UrgeTimerRepository>(
  (Ref ref) => UrgeTimerRepositoryImpl(ref.watch(urgeLogsDaoProvider)),
);

final Provider<StartUrgeTimerSessionUseCase> startUrgeTimerSessionUseCaseProvider =
    Provider<StartUrgeTimerSessionUseCase>(
  (Ref ref) => StartUrgeTimerSessionUseCase(ref.watch(urgeTimerRepositoryProvider)),
);

final Provider<CompleteUrgeTimerSessionUseCase> completeUrgeTimerSessionUseCaseProvider =
    Provider<CompleteUrgeTimerSessionUseCase>(
  (Ref ref) => CompleteUrgeTimerSessionUseCase(ref.watch(urgeTimerRepositoryProvider)),
);

final Provider<ManageGroundingNotesUseCase> manageGroundingNotesUseCaseProvider =
    Provider<ManageGroundingNotesUseCase>(
  (Ref ref) => ManageGroundingNotesUseCase(ref.watch(urgeTimerRepositoryProvider)),
);

final StreamProvider<List<GroundingNote>> activeGroundingNotesProvider =
    StreamProvider<List<GroundingNote>>(
  (Ref ref) => ref.watch(urgeTimerRepositoryProvider).watchActiveGroundingNotes(),
);

final StreamProvider<List<GroundingNote>> allGroundingNotesProvider =
    StreamProvider<List<GroundingNote>>(
  (Ref ref) => ref.watch(urgeTimerRepositoryProvider).watchAllGroundingNotes(),
);
