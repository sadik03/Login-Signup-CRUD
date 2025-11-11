import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/user.dart';
import '../models/user_data.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<UserData> _dataList = [];
  List<UserData> _filteredDataList = [];
  bool _isLoading = false;
  final _searchController = TextEditingController();

  // Form controllers for CRUD
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await ApiService.getAllData();
      setState(() {
        _dataList = data;
        _filteredDataList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Error loading data: $e',
        backgroundColor: Colors.red,
      );
    }
  }

  void _searchData(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredDataList = _dataList;
      });
    } else {
      setState(() {
        _filteredDataList = _dataList
            .where((data) =>
                data.name.toLowerCase().contains(query.toLowerCase()) ||
                data.email.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _showDataDialog({UserData? userData}) {
    final isEdit = userData != null;
    
    if (isEdit) {
      _nameController.text = userData.name;
      _emailController.text = userData.email;
      _ageController.text = userData.age.toString();
    } else {
      _nameController.clear();
      _emailController.clear();
      _ageController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Data' : 'Add New Data'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.isEmpty ||
                  _emailController.text.isEmpty ||
                  _ageController.text.isEmpty) {
                Fluttertoast.showToast(
                  msg: 'All fields are required',
                  backgroundColor: Colors.orange,
                );
                return;
              }

              final age = int.tryParse(_ageController.text);
              if (age == null) {
                Fluttertoast.showToast(
                  msg: 'Please enter a valid age',
                  backgroundColor: Colors.orange,
                );
                return;
              }

              Map<String, dynamic> result;
              if (isEdit) {
                result = await ApiService.updateData(
                  userData.id!,
                  _nameController.text,
                  _emailController.text,
                  age,
                );
              } else {
                result = await ApiService.insertData(
                  _nameController.text,
                  _emailController.text,
                  age,
                );
              }

              if (result['success']) {
                Fluttertoast.showToast(
                  msg: result['message'],
                  backgroundColor: Colors.green,
                );
                Navigator.pop(context);
                _loadData();
              } else {
                Fluttertoast.showToast(
                  msg: result['message'],
                  backgroundColor: Colors.red,
                );
              }
            },
            child: Text(isEdit ? 'Update' : 'Insert'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteData(UserData userData) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Data'),
        content: Text('Are you sure you want to delete ${userData.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final result = await ApiService.deleteData(userData.id!);
              
              if (result['success']) {
                Fluttertoast.showToast(
                  msg: result['message'],
                  backgroundColor: Colors.green,
                );
                Navigator.pop(context);
                _loadData();
              } else {
                Fluttertoast.showToast(
                  msg: result['message'],
                  backgroundColor: Colors.red,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.user.username}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchData,
              decoration: InputDecoration(
                labelText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
          ),

          // Data list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredDataList.isEmpty
                    ? const Center(
                        child: Text(
                          'No data found',
                          style: TextStyle(fontSize: 18),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredDataList.length,
                          itemBuilder: (context, index) {
                            final data = _filteredDataList[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue.shade100,
                                  child: Text(
                                    data.name[0].toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  data.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Email: ${data.email}'),
                                    Text('Age: ${data.age}'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      color: Colors.blue,
                                      onPressed: () => _showDataDialog(userData: data),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      color: Colors.red,
                                      onPressed: () => _deleteData(data),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDataDialog(),
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Data', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
