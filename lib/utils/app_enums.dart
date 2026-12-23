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

enum UserRole { customer, admin }

extension UserRoleLabel on UserRole {
  String get label => this == UserRole.admin ? 'Admin' : 'Customer';
}