import 'package:apknumero2/database/helper/contact_helper.dart';
import 'package:apknumero2/database/model/contact_model.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:apknumero2/view/contact_page.dart';
import 'package:url_launcher/url_launcher.dart';
enum OrderOptions {orderAZ, orderZA}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ContactHelper helper = ContactHelper();
  List<Contact> contacts = [];

  @override
  void initState() {
    super.initState();
    helper.getAllContacts().then((list) {
      setState(() {
        contacts = list;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contatos"),
        backgroundColor: Colors.red,
        centerTitle: true,
        actions: <Widget>[
        PopupMenuButton<OrderOptions>(
          itemBuilder: (context) => <PopupMenuEntry<OrderOptions>>[
            const PopupMenuItem<OrderOptions>(
              value: OrderOptions.orderAZ,
              child: Text("Ordenar de A-Z"),
            ),
            const PopupMenuItem<OrderOptions>(
              value: OrderOptions.orderZA,
              child: Text("Ordenar de Z-A"),
            ),
          ],
          onSelected: _orderList,
        )
      ],
      ),
      
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(onPressed: () {
        _showContactPage();
      },
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10.0),

        itemCount: contacts.length,
        itemBuilder: (context, index) {
          return _contactCard(context, index);
        },
      ),
    );
  }

  Widget _contactCard(BuildContext context, int index) {
    return GestureDetector(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: <Widget>[
              Container(
                width: 80.0,
                height: 80.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: contacts[index].image != null ?
                      FileImage(File(contacts[index].image!)) as ImageProvider :
                      const AssetImage("assets/images/avatar-15.png"),
                    fit: BoxFit.cover
                  )
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(contacts[index].name ?? "",
                      style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
                    ),
                    Text(contacts[index].email ?? "",
                      style: const TextStyle(fontSize: 18.0),
                    ),
                    Text(contacts[index].phone ?? "",
                      style: const TextStyle(fontSize: 18.0),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
      onTap: () {
        _showOptions(context, index);
      },
    );
  }

  void _showOptions(BuildContext context, int index) {
    showModalBottomSheet(context: context,
      builder: (context) {
        return BottomSheet(
          onClosing: () {},
          builder: (context) {
            return Container(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextButton(
                  child: const Text("Ligar",
                    style: TextStyle(color: Colors.green, fontSize: 20.0),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    launchUrl(Uri.parse("tel:${contacts[index].phone}"));
                  },
                  ),
                  TextButton(
                  child: const Text("Editar",
                    style: TextStyle(color: Colors.blue, fontSize: 20.0),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _showContactPage(contact: contacts[index]);
                  },
                  ),
                  TextButton(
                  child: const Text("Excluir",
                    style: TextStyle(color: Colors.red, fontSize: 20.0),
                  ),
                  onPressed: () {
                    showDialog(
                    context: context,
                    builder: (contextDialog) {
                      return AlertDialog(
                      title: const Text('Confirmar exclusão'),
                      content: const Text('Deseja realmente excluir este contato?'),
                      actions: [
                        TextButton(
                        child: const Text('Cancelar'),
                        onPressed: () => Navigator.pop(contextDialog),
                        ),
                        TextButton(
                        child: const Text('Excluir', style: TextStyle(color: Colors.red)),
                        onPressed: () async {
                          Navigator.pop(contextDialog); 
                          Navigator.pop(context); 
                          await helper.deleteContact(contacts[index].id!);
                          setState(() {
                          contacts.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Contato excluído")),
                          );
                        },
                        ),
                      ],
                      );
                    },
                    );
                  },
                  ),
                ],
              ),
            );
          },
        );
      }
    );
  }

  void _showContactPage({Contact? contact}) async {
    final recContact = await Navigator.push(context,
      MaterialPageRoute(builder: (context) => ContactPage(contact: contact,))
    );
    helper.getAllContacts().then((list) {
        setState(() {
          contacts = list;
        });
      });
    if (recContact != null) {
      if (contact != null) {
        await helper.updateContact(recContact);
      } else {
        await helper.saveContact(recContact);
      }
      helper.getAllContacts().then((list) {
        setState(() {
          contacts = list;
        });
      });
    }
}

void _orderList(OrderOptions result) {
    switch (result) {
      case OrderOptions.orderAZ:
        contacts.sort((a, b) {
          return a.name!.toLowerCase().compareTo(b.name!.toLowerCase());
        });
        break;
      case OrderOptions.orderZA:
        contacts.sort((a, b) {
          return b.name!.toLowerCase().compareTo(a.name!.toLowerCase());
        });
        break;
    }
    setState(() {});
  }

}