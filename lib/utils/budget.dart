// Budget rules for the order planner. Pure functions on whole cents, so they
// are easy to unit test.

/// True if adding an item costing [itemCents] keeps [totalCents] within
/// [targetCents]. Landing exactly on the target counts as fitting.
bool fitsBudget(int totalCents, int itemCents, int targetCents) =>
    totalCents + itemCents <= targetCents;

/// How far over [targetCents] the total would go after adding [itemCents].
/// Returns 0 when it still fits.
int overBy(int totalCents, int itemCents, int targetCents) {
  final over = totalCents + itemCents - targetCents;
  return over > 0 ? over : 0;
}
