import 'person.dart';
import 'receipt_item.dart';

class Receipt {
  final List<ReceiptItem> _items = [];
  final List<Person> _people = [];
  final Map<ReceiptItem, Set<Person>> _assignments = {};

  // Getters
  List<ReceiptItem> get items => List.unmodifiable(_items);
  List<Person> get people => List.unmodifiable(_people);

  // Receipt Items Methods
  void addItem(ReceiptItem item) {
    _items.add(item);
  }

  void removeItem(ReceiptItem item) {
    _items.remove(item);
    _assignments.remove(item);
  }

  // Person Methods
  void addPerson(Person person) {
    _people.add(person);
  }

  void removePerson(Person person) {
    _people.remove(person);

    for (var key in _assignments.keys) {
      _assignments[key]!.remove(person);
    }
  }

  // Assignment Methods
  bool assignPersonToItem(ReceiptItem item, Person person) {
    // 1. Validate the item and person.
    if (!_people.contains(person) || !_items.contains(item)) {
      return false;
    }
    // 2. If the key doesn't exist, create an empty set and insert it
    if (!_assignments.containsKey(item)) {
      Set<Person> assignedPeople = {};
      _assignments[item] = assignedPeople;
    }
    // 3. Add the person to the set and return the result
    return _assignments[item]!.add(person);
  }

  // Unassigns person from item
  bool unassignPersonFromItem(ReceiptItem item, Person person) {
    // Validate the item and person.
    if (!_people.contains(person) ||
        !_items.contains(item) ||
        !_assignments.containsKey(item)) {
      return false;
    }

    return _assignments[item]!.remove(person);
  }

  // Returns true if an item is assigned to a given person
  bool isPersonAssignedToItem(ReceiptItem item, Person person) {
    if (!_people.contains(person) ||
        !_items.contains(item) ||
        !_assignments.containsKey(item)) {
      return false;
    }

    return _assignments[item]!.contains(person);
  }

  double calculateSubtotal() {
    double total = 0;

    for (final item in _items) {
      total += item.price;
    }

    return total;
  }

  double calculatePersonTotal(Person person) {
    // If the person is not on the receipt, fails
    if (!_people.contains(person)) {
      throw ArgumentError('Person is not on the receipt');
    }

    double personTotal = 0.00;

    // If someone's name is on an item, calculate their share of it and add it to their total owed.
    for (ReceiptItem item in _assignments.keys) {
      if (isPersonAssignedToItem(item, person)) {
        int numOfPeople = _assignments[item]!.length;
        personTotal += item.price / numOfPeople;
      }
    }
    return personTotal;
  }
}
