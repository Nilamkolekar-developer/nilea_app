enum SortOption { featured, newest, priceLow, priceHigh }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.featured:
        return 'Featured';
      case SortOption.newest:
        return 'Newest first';
      case SortOption.priceLow:
        return 'Price: low to high';
      case SortOption.priceHigh:
        return 'Price: high to low';
    }
  }
}

/// The names are the same as on the server.
enum UserRole { customer, admin, manager, delivery }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.customer => 'Customer',
        UserRole.admin => 'Admin',
        UserRole.manager => 'Manager',
        UserRole.delivery => 'Delivery person',
      };
}