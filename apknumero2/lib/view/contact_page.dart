import 'package:apknumero2/database/helper/contact_helper.dart';
import 'package:flutter/material.dart';
import 'package:apknumero2/database/model/contact_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class ContactPage extends StatefulWidget {
  final Contact? contact;
  const ContactPage({super.key, this.contact});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  Contact? _editedContact;
  bool _userEdited = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _imageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final ContactHelper helper = ContactHelper();
  final phoneMask = MaskTextInputFormatter(
      mask: '(##) #####-####',
      filter: { "#": RegExp(r'[0-9]') },
      type: MaskAutoCompletionType.lazy);

  @override
  void initState() {
    super.initState();
    if (widget.contact != null) {
      _editedContact = widget.contact;
      _nameController.text = _editedContact?.name ?? "";
      _emailController.text = _editedContact?.email ?? "";
      _phoneController.text = _editedContact?.phone ?? "";
      _imageController.text = _editedContact?.image ?? "";
    } else{
      _editedContact = Contact(name: "", email: "", phone: "", image: "");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_userEdited) {
          final shouldLeave = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Descartar alterações?'),
                  content: const Text('Você fez alterações. Deseja sair sem salvar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Sair'),
                    ),
                  ],
                ),
              ) ??
              false;
          return shouldLeave;
        }
        return true;
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text((_editedContact?.name?.isNotEmpty ?? false)
            ? _editedContact!.name!
            : "Novo Contato"),
        centerTitle: true,
      ),
    body: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
        children: [
          GestureDetector(
            onTap: _selectImage,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: _editedContact?.image != null && _editedContact!.image!.isNotEmpty
                      ? FileImage(File(_editedContact!.image!))
                      : const AssetImage("assets/images/avatar-15.png") as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(labelText: "Nome"),
            onChanged: (text) {
              _userEdited = true;
              setState(() {
                _editedContact?.name = text;
              });
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'O nome é obrigatório.';
              }
              return null;
            },
          ),
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(labelText: "Email"),
            keyboardType: TextInputType.emailAddress,
            onChanged: (text) {
              _userEdited = true;
              _editedContact?.email = text;
            },
            validator: (value) {
              final email = (value ?? '').trim();
              if (email.isEmpty) return null; 
              final strongEmailRegex = RegExp(r'^[\w\.-]+@[\w\-]+(\.[\w\-]+)+$');
              if (!strongEmailRegex.hasMatch(email)) {
                return 'Informe um email válido (ex.: nome@dominio.com)';
              }
              return null;
            },
          ),
          TextFormField(
            controller: _phoneController,
            decoration: InputDecoration(labelText: "Telefone"),
            keyboardType: TextInputType.phone,
            inputFormatters: [phoneMask],
            onChanged: (text) {
              _userEdited = true;
              _editedContact?.phone = text;
              final digits = phoneMask.getUnmaskedText();
              if (digits.length <= 10 && phoneMask.getMask() != '(##) ####-####') {
                phoneMask.updateMask(mask: '(##) ####-####');
              } else if (digits.length > 10 && phoneMask.getMask() != '(##) #####-####') {
                phoneMask.updateMask(mask: '(##) #####-####');
              }
            },
            validator: (value) {
              final raw = phoneMask.getUnmaskedText();
              if (raw.isEmpty) return null;
              if (raw.length < 10 || raw.length > 11) {
                return 'Telefone deve ter 10 a 11 dígitos';
              }
              return null;
            },
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState?.validate() ?? false) {
                _saveContact();
              }
            },
            child: const Text("Salvar"),
          ),
        ],
      ),
    ),
  ),
),
    );
  }

  Future<void> _selectImage() async{
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _userEdited = true;
        _editedContact?.image = image.path;
      });
    }
  }

  Future<void> _saveContact() async {
    if (_editedContact?.image == "") {
      _editedContact?.image = null;
    }
    if (_editedContact?.name != null && _editedContact!.name!.isNotEmpty) {
      if (_editedContact?.id != null) {
        await helper.updateContact(_editedContact!);
      } else {
        await helper.saveContact(_editedContact!);
      }
      Navigator.pop(context, _editedContact);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("O nome é obrigatório.")),
      );
    }
  }

}