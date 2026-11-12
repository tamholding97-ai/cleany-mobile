/// A service type found by Search.
class SearchService {
  const SearchService({
    required this.k,
    required this.category,
    required this.cleany,
    required this.partners,
  });

  final String k, category;
  final bool cleany;
  final List<String> partners;
}

/// `search()`: services, categories and companies; products and shop
/// categories come from the Shop.
class SearchResults {
  const SearchResults({
    this.services = const [],
    this.categories = const [],
    this.companies = const [],
  });

  final List<SearchService> services;
  final List<String> categories, companies;

  int get total => services.length + categories.length + companies.length;
}
