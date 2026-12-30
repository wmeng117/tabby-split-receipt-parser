import 'package:flutter/material.dart';
import '../models/person.dart';
import '../models/receipt_item.dart';
import '../models/receipt.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final Receipt receipt = Receipt();

  final TextEditingController itemNameInput = TextEditingController();
  final TextEditingController itemPriceInput = TextEditingController();

  @override
  void dispose() {
    itemNameInput.dispose();
    itemPriceInput.dispose();
    super.dispose();
  }

  void _addItem() {
    double? actualPrice = double.tryParse(
      itemPriceInput.text,
    ); // Price from user input parsed as double within the button.
    if (actualPrice == null) {
      // Show an error message or handle invalid input
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );

      return;
    } else {
      setState(() {
        receipt.addItem(
          ReceiptItem(name: itemNameInput.text, price: actualPrice),
        );
      });
    }
  }

  void _addPerson() {
    final nameInput = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Person'),
          content: TextField(
            controller: nameInput,
            decoration: InputDecoration(labelText: 'Person name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                final name = nameInput.text.trim();

                if (name.isEmpty) return;

                setState(() {
                  receipt.addPerson(Person(name: name));
                });

                Navigator.pop(context);
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _choosePerson(ReceiptItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Who had ${item.name}?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: receipt.people.map((person) {
                  return CheckboxListTile(
                    title: Text(person.name),
                    value: receipt.isPersonAssignedToItem(item, person),
                    onChanged: (bool? value) {
                      // If checked, assign person to item
                      setState(() {
                        if (value == true) {
                          receipt.assignPersonToItem(item, person);
                        }
                        // if unchecked, unassign
                        if (value == false) {
                          receipt.unassignPersonFromItem(item, person);
                        }
                      });
                      setDialogState(() {});
                    },
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color.fromARGB(255, 27, 135, 182)),

      body: Column(
        children: <Widget>[
          // Receipt Items live here on the screen
          Expanded(
            child: ListView.builder(
              itemCount: receipt.items.length,
              itemBuilder: (context, index) {
                ReceiptItem curr = receipt.items[index];
                return ListTile(
                  title: Text(curr.name),
                  trailing: Text('\$${curr.price}'),
                  onTap: () {
                    _choosePerson(curr);
                  },
                );
              },
            ),
          ),

          // People live here on screen
          Expanded(
            child: ListView.builder(
              itemCount: receipt.people.length,
              itemBuilder: (context, index) {
                Person curr = receipt.people[index];
                return ListTile(
                  title: Text(curr.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('\$${receipt.calculatePersonTotal(curr)}'),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Delete',
                        onPressed: () {
                          setState(() {
                            receipt.removePerson(curr);
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Place to add item name
          TextField(
            controller: itemNameInput,
            decoration: InputDecoration(labelText: 'Item name'),
          ),

          // Place to add item price
          TextField(
            controller: itemPriceInput,
            decoration: InputDecoration(labelText: 'Price'),
          ),

          Row(
            children: [
              // Button for adding Item
              ElevatedButton(
                onPressed: () {
                  _addItem();
                },
                child: Text('Add Item'),
              ),

              // Button for adding person
              ElevatedButton(
                onPressed: () {
                  _addPerson();
                },
                child: Text('Add Person'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
