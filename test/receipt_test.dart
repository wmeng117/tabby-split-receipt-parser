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
  // assignItem() Tests
  // --------------------

  test('Assign a person to an unassigned item', () {
    bool result = receipt.assignItem(pizza, alice);

    expect(result, true);
    expect(receipt.isAssigned(pizza, alice), true);
  });

  test('Item initially has no assignments', () {
    expect(receipt.isAssigned(pizza, alice), false);
  });

  test('Item can have a second person assigned to it', () {
    Person bob;
    bob = Person(name:'Bob');
    receipt.addPerson(bob);
    receipt.assignItem(pizza, alice);
    receipt.assignItem(pizza, bob);
 
    expect(receipt.isAssigned(pizza, alice), true);
    expect(receipt.isAssigned(pizza, bob), true);
  });

  test('You cannot assign the same person to an item twice', () {
    receipt.assignItem(pizza, alice);
    
    expect(receipt.assignItem(pizza, alice), false);
  });
  test('Cannot assign an item to a person not on the receipt', () {
    Person bob;
    bob = Person(name:'Bob');
    // Bob is never added to the receipt
    
    expect(receipt.assignItem(pizza, bob), false);
  });

  test('Cannot add a person to an item that is not on the receipt', () {
    ReceiptItem tacos = new ReceiptItem(name: 'tacos', price: 15);
    // Tacos are never added to the receipt

    expect(receipt.assignItem(tacos, alice), false);
  });

  
  // --------------------
  // unassignItem() Tests
  // --------------------
  
  test('Unassign an assigned person', () {
    receipt.assignItem(pizza, alice);

    bool result = receipt.unassignItem(pizza, alice);

    expect(result, true);
    expect(receipt.isAssigned(pizza, alice), false);
  });

  test('Unassign a person who was not assigned', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);
    receipt.assignItem(pizza, alice);

    bool result = receipt.unassignItem(pizza, bob);

    expect(result, false);
    expect(receipt.isAssigned(pizza, alice), true);
  });

  test('Unassign from an item with no assignments', () {
    bool result = receipt.unassignItem(pizza, alice);

    expect(result, false);
  });

  test('Unassign a person twice', () {
    receipt.assignItem(pizza, alice);
    receipt.unassignItem(pizza, alice);

    bool result = receipt.unassignItem(pizza, alice);

    expect(result, false);
    expect(receipt.isAssigned(pizza, alice), false);
  });

  test('Unassign one person without affecting others', () {
    Person bob = Person(name: 'Bob');
    receipt.addPerson(bob);
    receipt.assignItem(pizza, alice);
    receipt.assignItem(pizza, bob);

    bool result = receipt.unassignItem(pizza, alice);

    expect(result, true);
    expect(receipt.isAssigned(pizza, alice), false);
    expect(receipt.isAssigned(pizza, bob), true);
  });

  test('Unassign an invalid person or item', () {
    Person bob = Person(name: 'Bob');
    ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);
    receipt.assignItem(pizza, alice);

    expect(receipt.unassignItem(pizza, bob), false);
    expect(receipt.unassignItem(burger, alice), false);
    expect(receipt.isAssigned(pizza, alice), true);
  });

  // --------------------
  // isAssigned() Tests
  // --------------------

  test('Check an assigned person', () {
    receipt.assignItem(pizza, alice);

    expect(receipt.isAssigned(pizza, alice), true);
  });

  test('Check an unassigned person', () {
    expect(receipt.isAssigned(pizza, alice), false);
  });

  test('Check a previously unassigned person', () {
    receipt.assignItem(pizza, alice);
    receipt.unassignItem(pizza, alice);

    expect(receipt.isAssigned(pizza, alice), false);
  });

  test('Check an invalid person or item', () {
    Person bob = Person(name: 'Bob');
    ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);
    receipt.assignItem(pizza, alice);

    expect(receipt.isAssigned(pizza, bob), false);
    expect(receipt.isAssigned(burger, alice), false);
  });


  // -----------------------------
  // calculatePersonTotal() tests
  // ------------------------------
test('Person with no assigned items owes nothing', () {
  expect(receipt.calculatePersonTotal(alice), 0.0);
});

test('Person assigned an entire item owes its full price', () {
  receipt.assignItem(pizza, alice);

  expect(receipt.calculatePersonTotal(alice), 20.0);
});

test('Two people split an item equally', () {
  Person bob = Person(name: 'Bob');
  receipt.addPerson(bob);

  receipt.assignItem(pizza, alice);
  receipt.assignItem(pizza, bob);

  expect(receipt.calculatePersonTotal(alice), 10.0);
  expect(receipt.calculatePersonTotal(bob), 10.0);
});

test('Person total includes multiple assigned items', () {
  Person bob = Person(name: 'Bob');
  ReceiptItem burger = ReceiptItem(name: 'Burger', price: 15);

  receipt.addPerson(bob);
  receipt.addItem(burger);

  receipt.assignItem(pizza, alice);
  receipt.assignItem(pizza, bob);
  receipt.assignItem(burger, alice);

  expect(receipt.calculatePersonTotal(alice), 25.0);
  expect(receipt.calculatePersonTotal(bob), 10.0);
});

test('Person total updates after unassignment', () {
  Person bob = Person(name: 'Bob');
  receipt.addPerson(bob);

  receipt.assignItem(pizza, alice);
  receipt.assignItem(pizza, bob);

  expect(receipt.calculatePersonTotal(alice), 10.0);

  receipt.unassignItem(pizza, bob);

  expect(receipt.calculatePersonTotal(alice), 20.0);
  expect(receipt.calculatePersonTotal(bob), 0.0);
});

test('Calculating total for an invalid person throws an error', () {
  Person bob = Person(name: 'Bob');

  expect(
    () => receipt.calculatePersonTotal(bob),
    throwsArgumentError,
  );
});






}