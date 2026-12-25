import 'package:flutter_test/flutter_test.dart';
import 'package:test/models/person.dart';
import 'package:test/models/receipt.dart';
import 'package:test/models/receipt_item.dart';

void main() {
  late Receipt receipt;
  late Person alice;
  late ReceiptItem pizza;

  setUp(() {
    receipt = Receipt();
    alice = Person(name: 'Alice');
    pizza = ReceiptItem(name: 'Pizza', price: 20);

    receipt.addPerson(alice);
    receipt.addItem(pizza);
  });

  // --------------------
  // 	assignPersonToItem()
  // --------------------

  test('Assign a person to an unassigned item', () {
    bool result = receipt.assignPersonToItem(pizza, alice);

    expect(result, true);
    expect(receipt.isPersonAssignedToItem(pizza, alice), true);
  });

  test('Item initially has no assignments', () {
    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
  });

  test('Item can have a second person assigned to it', () {
    Person bob;
    bob = Person(name: 'Bob');
    receipt.addPerson(bob);
    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    expect(receipt.isPersonAssignedToItem(pizza, alice), true);
    expect(receipt.isPersonAssignedToItem(pizza, bob), true);
  });

  test('You cannot assign the same person to an item twice', () {
    receipt.assignPersonToItem(pizza, alice);

    expect(receipt.assignPersonToItem(pizza, alice), false);
  });
  test('Cannot assign an item to a person not on the receipt', () {
    Person bob;
    bob = Person(name: 'Bob');
    // Bob is never added to the receipt

    expect(receipt.assignPersonToItem(pizza, bob), false);
  });

  test('Cannot add a person to an item that is not on the receipt', () {
    ReceiptItem tacos = new ReceiptItem(name: 'tacos', price: 15);
    // Tacos are never added to the receipt

    expect(receipt.assignPersonToItem(tacos, alice), false);
  });

  // --------------------
  // unassignPersonFromItem() Tests
  // --------------------

  test('Unassign an assigned person', () {
    receipt.assignPersonToItem(pizza, alice);

    bool result = receipt.unassignPersonFromItem(pizza, alice);

    expect(result, true);
    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
  });

  test('Unassign a person who was not assigned', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);
    receipt.assignPersonToItem(pizza, alice);

    bool result = receipt.unassignPersonFromItem(pizza, bob);

    expect(result, false);
    expect(receipt.isPersonAssignedToItem(pizza, alice), true);
  });

  test('Unassign from an item with no assignments', () {
    bool result = receipt.unassignPersonFromItem(pizza, alice);

    expect(result, false);
  });

  test('Unassign a person twice', () {
    receipt.assignPersonToItem(pizza, alice);
    receipt.unassignPersonFromItem(pizza, alice);

    bool result = receipt.unassignPersonFromItem(pizza, alice);

    expect(result, false);
    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
  });

  test('Unassign one person without affecting others', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);
    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    bool result = receipt.unassignPersonFromItem(pizza, alice);

    expect(result, true);
    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
    expect(receipt.isPersonAssignedToItem(pizza, bob), true);
  });

  test('Unassign an invalid person or item', () {
    Person bob = Person(name: 'Bob');
    ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);
    receipt.assignPersonToItem(pizza, alice);

    expect(receipt.unassignPersonFromItem(pizza, bob), false);
    expect(receipt.unassignPersonFromItem(burger, alice), false);
    expect(receipt.isPersonAssignedToItem(pizza, alice), true);
  });

  // --------------------
  // 	isPersonAssignedToItem() Tests
  // --------------------

  test('Check an assigned person', () {
    receipt.assignPersonToItem(pizza, alice);

    expect(receipt.isPersonAssignedToItem(pizza, alice), true);
  });

  test('Check an unassigned person', () {
    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
  });

  test('Check a previously unassigned person', () {
    receipt.assignPersonToItem(pizza, alice);
    receipt.unassignPersonFromItem(pizza, alice);

    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
  });

  test('Check an invalid person or item', () {
    Person bob = Person(name: 'Bob');
    ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);
    receipt.assignPersonToItem(pizza, alice);

    expect(receipt.isPersonAssignedToItem(pizza, bob), false);
    expect(receipt.isPersonAssignedToItem(burger, alice), false);
  });

  // -----------------------------
  // calculatePersonTotal() tests
  // ------------------------------
  test('Person with no assigned items owes nothing', () {
    expect(receipt.calculatePersonTotal(alice), 0.0);
  });

  test('Person assigned an entire item owes its full price', () {
    receipt.assignPersonToItem(pizza, alice);

    expect(receipt.calculatePersonTotal(alice), 20.0);
  });

  test('Two people split an item equally', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);

    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    expect(receipt.calculatePersonTotal(alice), 10.0);
    expect(receipt.calculatePersonTotal(bob), 10.0);
  });

  test('Person total includes multiple assigned items', () {
    Person bob = Person(name: 'Bob');
    ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);

    receipt.addPerson(bob);
    receipt.addItem(burger);

    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);
    receipt.assignPersonToItem(burger, alice);

    expect(receipt.calculatePersonTotal(alice), 25.0);
    expect(receipt.calculatePersonTotal(bob), 10.0);
  });

  test('Person total updates after unassignment', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);

    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    expect(receipt.calculatePersonTotal(alice), 10.0);

    receipt.unassignPersonFromItem(pizza, bob);

    expect(receipt.calculatePersonTotal(alice), 20.0);
    expect(receipt.calculatePersonTotal(bob), 0.0);
  });

  test('Calculating total for an invalid person throws an error', () {
    Person bob = Person(name: 'Bob');

    expect(() => receipt.calculatePersonTotal(bob), throwsArgumentError);
  });

  test('Total calculates correctly after removing a person', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);

    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    expect(receipt.calculatePersonTotal(alice), 10.0);

    receipt.removePerson(bob);

    expect(receipt.calculatePersonTotal(alice), 20.0);
    expect(receipt.people.contains(bob), false);
  });

  test('Total calculates correctly after removing an item', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);

    receipt.assignPersonToItem(pizza, alice);
    receipt.assignPersonToItem(pizza, bob);

    expect(receipt.calculatePersonTotal(alice), 10.0);

    receipt.removeItem(pizza);

    expect(receipt.items.contains(pizza), false);
    expect(receipt.calculatePersonTotal(alice), 0.0);
    expect(receipt.calculatePersonTotal(bob), 0.0);

    receipt.addItem(pizza);

    expect(receipt.isPersonAssignedToItem(pizza, alice), false);
    expect(receipt.isPersonAssignedToItem(pizza, bob), false);
  });
}
