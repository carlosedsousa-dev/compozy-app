import '../loop_definition.dart';
import '../loop_run_result.dart';

export '../loop_definition.dart';
export '../loop_run_result.dart';

/// Domain interface for retrieving CompozyOS Loop definitions and details.
abstract class LoopRepository {
  /// Fetches all registered loops in the current daemon workspace.
  Future<List<LoopDefinition>> getLoops();

  /// Fetches details (including contract and inputs) for a specific loop by
  /// [name] from the active workspace.
  ///
  /// Throws a typed workspace error when no workspace can be resolved and a
  /// not-found error when the daemon reports the loop does not exist.
  Future<LoopDefinition> getLoopDetails(String name);

  /// Starts a new execution of [name] with optional [inputs] through the
  /// workspace-scoped run endpoint of the active workspace.
  Future<LoopRunResult> runLoop(
    String name, {
    Map<String, dynamic> inputs = const {},
  });
}
