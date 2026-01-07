import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegistrationForm extends StatefulWidget {
  final String eventName;
  RegistrationForm({required this.eventName});

  @override
  _RegistrationFormState createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  
  bool _isSubmitting = false;

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);
      
      bool success = await ApiService().submitRegistration(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _phoneController.text.trim(),
      );

      setState(() => _isSubmitting = false);

      if (success) {
        // Hiện thông báo thành công
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text("Thành công!"),
            content: Text("Bạn đã đăng ký tham gia: ${widget.eventName}"),
            actions: [
              TextButton(onPressed: () {
                Navigator.pop(ctx); // Đóng dialog
                Navigator.pop(context); // Quay về trang danh sách
              }, child: Text("Đóng"))
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Đăng ký thất bại. Vui lòng thử lại!"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Đăng Ký Tham Gia")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Sự kiện: ${widget.eventName}", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              SizedBox(height: 20),

              // Họ tên
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Họ và Tên",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => val == null || val.isEmpty ? "Vui lòng nhập họ tên" : null,
              ),
              SizedBox(height: 15),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Vui lòng nhập Email";
                  // Regex kiểm tra email
                  bool emailValid = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(val);
                  return emailValid ? null : "Email không hợp lệ";
                },
              ),
              SizedBox(height: 15),

              // Số điện thoại
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Số điện thoại",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (val) => val == null || val.isEmpty ? "Vui lòng nhập số điện thoại" : null,
              ),
              SizedBox(height: 30),

              // Nút Submit
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                  child: _isSubmitting 
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("GỬI ĐĂNG KÝ", style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}