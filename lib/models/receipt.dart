import 'person.dart';
import 'receipt_item.dart';

class Receipt {
  final List<ReceiptItem> _items = [];
  final List<Person> _people = [];

  // Getters
  List<ReceiptItem> get items => List.unmodifiable(_items);
  List<Person> get people => List.unmodifiable(_people);

  void addItem(ReceiptItem item) {
    _items.add(item);
  }

  void removeItem(ReceiptItem item) {
    _items.remove(item);
  }

  void addPerson(Person person) {
    _people.add(person);
  }

  void removePerson(Person person) {
    _people.remove(person);
  }

  double calculateSubtotal() {
    double total = 0;

    for (final item in _items) {
      total += item.price;
    }

    return total;
  }
}
