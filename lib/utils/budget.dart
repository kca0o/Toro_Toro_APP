// Landing exactly on the target counts as fitting.
bool fitsBudget(int totalCents, int itemCents, int targetCents) =>
    totalCents + itemCents <= targetCents;

int overBy(int totalCents, int itemCents, int targetCents) {
  final over = totalCents + itemCents - targetCents;
  return over > 0 ? over : 0;
}
