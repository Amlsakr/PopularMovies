abstract interface class UserScopedDataCleaner {
  Future<void> clearOwner(String owner);
}
