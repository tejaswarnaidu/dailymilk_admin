import 'package:flutter/foundation.dart';
import '../model/collection_model.dart';

class CollectionProvider extends ChangeNotifier {
  List<Collection> _collections = [];

  List<Collection> get collections => _collections;

  void addCollection(Collection newCollection) {
    _collections.add(newCollection);
    notifyListeners();
  }

// Implement other methods like update, delete, fetch, etc.
}
