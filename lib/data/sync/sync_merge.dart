/// What to do when Cloud has something else than we thought.
enum Merge {
  /// The same on both sides. Nothing to do.
  agree,

  /// Cloud's goes here. Ours becomes a waypoint of its own.
  copy,

  /// Ours once more, now that we know what Cloud has.
  sendAgain,

  /// Deleted here, but changed on another phone: it comes back.
  bringBack,

  /// Deleted on another phone.
  removeHere,

  /// Deleted in Cloud before this phone joined. Ours starts as a new one.
  newId,

  /// The track gets the name from Cloud.
  takeName,
}

/// The rules when a change was not accepted. They know neither the database
/// nor the network. Nothing a person wrote may get lost without a deletion.
///
/// [here], [there]: it exists on this phone, and in Cloud. [same]: with the
/// same content. [known]: we had a version from Cloud before. [edited]: of a
/// track, the person gave it a name here that Cloud has not got. Of a waypoint,
/// false only if it was sent to compare after Cloud was restored.
Merge mergeWaypoint({
  required bool here,
  required bool there,
  required bool same,
  bool edited = true,
}) => switch ((here, there)) {
  (false, false) => Merge.agree,
  (true, false) => edited ? Merge.sendAgain : Merge.removeHere,
  (false, true) => Merge.bringBack,
  (true, true) => same ? Merge.agree : Merge.copy,
};

Merge mergeTrack({
  required bool here,
  required bool there,
  required bool known,
  required bool edited,
}) => switch ((here, there)) {
  (false, false) => Merge.agree,
  (false, true) => Merge.sendAgain,
  (true, false) => known ? Merge.removeHere : Merge.newId,
  (true, true) => edited ? Merge.sendAgain : Merge.takeName,
};
