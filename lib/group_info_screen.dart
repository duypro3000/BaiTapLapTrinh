import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class GroupInfoScreen extends StatefulWidget {
  const GroupInfoScreen({super.key});

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  int _selectedIndex = 0;
  final List<_Member> _members = []; // Start with an empty list

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();
  final TextEditingController _mssvController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  File? _selectedImage;
  bool _isEditing = false;
  int _editIndex = -1;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _addOrUpdateMember() {
    if (_nameController.text.isNotEmpty &&
        _roleController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _dateOfBirthController.text.isNotEmpty &&
        _mssvController.text.isNotEmpty &&
        _courseController.text.isNotEmpty) {
      setState(() {
        final newMember = _Member(
          name: _nameController.text,
          role: _roleController.text,
          description: _descriptionController.text,
          dateOfBirth: _dateOfBirthController.text,
          mssv: _mssvController.text,
          course: _courseController.text,
          imageAsset: _selectedImage,
        );
        if (_isEditing && _editIndex >= 0 && _editIndex < _members.length) {
          _members[_editIndex] = newMember;
          _isEditing = false;
          _editIndex = -1;
        } else if (_members.length < 5) { // Limit to 5 members
          _members.add(newMember);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã đạt giới hạn 5 thành viên!')),
          );
        }
        _clearForm();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin!')),
      );
    }
  }

  void _editMember(int index) {
    setState(() {
      _isEditing = true;
      _editIndex = index;
      final member = _members[index];
      _nameController.text = member.name;
      _roleController.text = member.role;
      _descriptionController.text = member.description;
      _dateOfBirthController.text = member.dateOfBirth;
      _mssvController.text = member.mssv;
      _courseController.text = member.course;
      _selectedImage = member.imageAsset != null ? File(member.imageAsset!.path) : null;
    });
  }

  void _clearForm() {
    _nameController.clear();
    _roleController.clear();
    _descriptionController.clear();
    _dateOfBirthController.clear();
    _mssvController.clear();
    _courseController.clear();
    _selectedImage = null;
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _descriptionController.dispose();
    _dateOfBirthController.dispose();
    _mssvController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin nhóm'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  _members.length,
                      (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => _onPageChanged(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _selectedIndex == index ? Colors.blue : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: _selectedIndex == index ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          if (_members.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editMember(_selectedIndex),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_members.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Chưa có thành viên. Vui lòng thêm thành viên mới.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            else
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: PageView.builder(
                  itemCount: _members.length,
                  onPageChanged: _onPageChanged,
                  controller: PageController(initialPage: _selectedIndex),
                  itemBuilder: (BuildContext context, int index) {
                    final _Member member = _members[index];
                    return _buildStudentCard(member);
                  },
                ),
              ),
            Container(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _selectedImage != null
                            ? Image.file(_selectedImage!, fit: BoxFit.cover)
                            : const Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Họ tên',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _roleController,
                      decoration: const InputDecoration(
                        labelText: 'Vai trò',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _dateOfBirthController,
                      decoration: const InputDecoration(
                        labelText: 'Ngày sinh (dd/mm/yyyy)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _mssvController,
                      decoration: const InputDecoration(
                        labelText: 'MSSV',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _courseController,
                      decoration: const InputDecoration(
                        labelText: 'Khóa (yyyy - yyyy)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _addOrUpdateMember,
                      child: Text(_isEditing ? 'Cập nhật' : 'Thêm thành viên'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(_Member member) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Phần header với logo trường (giả lập)
            Container(
              width: double.infinity,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Stack(
                children: [
                  // Logo trường (thay bằng Image.asset nếu có file logo)
                  Positioned(
                    left: 16,
                    top: 16,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.yellow,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.school, color: Colors.orange, size: 24),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: const Text(
                      'ĐẠI HỌC CÔNG NGHỆ TP.HCM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 40,
                    left: 16,
                    right: 16,
                    child: Text(
                      'THẺ SINH VIÊN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            // Phần thân thẻ
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Ảnh thành viên
                  Container(
                    width: 120,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: member.imageAsset != null
                          ? Image.file(member.imageAsset!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 60))
                          : const Icon(Icons.person, size: 60, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Họ tên
                  Text(
                    'Họ tên: ${member.name}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  // Vai trò và mô tả
                  Text(
                    'Vai trò: ${member.role}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.description,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  // Thông tin thẻ sinh viên
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ngày sinh: ${member.dateOfBirth}'),
                        const SizedBox(height: 4),
                        Text('MSSV: ${member.mssv}'),
                        const SizedBox(height: 4),
                        Text('Khóa: ${member.course}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Member {
  const _Member({
    required this.name,
    required this.role,
    required this.description,
    required this.dateOfBirth,
    required this.mssv,
    required this.course,
    this.imageAsset,
  });
  final String name;
  final String role;
  final String description;
  final String dateOfBirth;
  final String mssv;
  final String course;
  final File? imageAsset;
}