/// Sizes a customer can choose, by category. Other categories have no size.
const Map<String, List<String>> _sizes = {
  'Rings': [
    '6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16',
    '17', '18', '19', '20', '21', '22', '23', '24', '25',
  ],
  'Bangles': ['2.2', '2.4', '2.6', '2.8', '2.10'],
};

List<String> sizesFor(String category) => _sizes[category] ?? const [];