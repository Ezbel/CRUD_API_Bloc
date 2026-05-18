import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/recipe.dart';
import '../bloc/recipe_bloc.dart';
import '../bloc/recipe_event.dart';

class EditRecipeScreen extends StatefulWidget {
  final Recipe recipe;
  const EditRecipeScreen({super.key, required this.recipe});
  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}

class _EditRecipeScreenState extends State<EditRecipeScreen> {
  static const Color _primary = Color(0xFFE8824A);
  static const Color _bg = Color(0xFFFFF5EE);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cuisineCtrl;
  late final TextEditingController _prepCtrl;
  late final TextEditingController _cookCtrl;
  late final TextEditingController _servingsCtrl;
  late final TextEditingController _calCtrl;
  late final TextEditingController _imageCtrl;

  late String _difficulty;
  late String _mealType;
  late List<String> _ingredients;
  late List<String> _instructions;

  final _difficulties = ['Easy', 'Medium', 'Hard'];
  final _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Dessert'];

  @override
  void initState() {
    super.initState();
    final r = widget.recipe;
    _nameCtrl = TextEditingController(text: r.name);
    _cuisineCtrl = TextEditingController(text: r.cuisine);
    _prepCtrl = TextEditingController(text: r.prepTimeMinutes.toString());
    _cookCtrl = TextEditingController(text: r.cookTimeMinutes.toString());
    _servingsCtrl = TextEditingController(text: r.servings.toString());
    _calCtrl = TextEditingController(text: r.caloriesPerServing.toInt().toString());
    _imageCtrl = TextEditingController(text: r.image);
    _difficulty = _difficulties.contains(r.difficulty) ? r.difficulty : 'Easy';
    _mealType = r.mealType.isNotEmpty && _mealTypes.contains(r.mealType.first) ? r.mealType.first : 'Dinner';
    _ingredients = List<String>.from(r.ingredients.isNotEmpty ? r.ingredients : ['']);
    _instructions = List<String>.from(r.instructions.isNotEmpty ? r.instructions : ['']);
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _cuisineCtrl, _prepCtrl, _cookCtrl, _servingsCtrl, _calCtrl, _imageCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameCtrl.text.trim(),
      'cuisine': _cuisineCtrl.text.trim(),
      'difficulty': _difficulty,
      'mealType': [_mealType],
      'prepTimeMinutes': int.tryParse(_prepCtrl.text) ?? widget.recipe.prepTimeMinutes,
      'cookTimeMinutes': int.tryParse(_cookCtrl.text) ?? widget.recipe.cookTimeMinutes,
      'servings': int.tryParse(_servingsCtrl.text) ?? widget.recipe.servings,
      'caloriesPerServing': double.tryParse(_calCtrl.text) ?? widget.recipe.caloriesPerServing,
      'image': _imageCtrl.text.trim().isNotEmpty ? _imageCtrl.text.trim() : widget.recipe.image,
      'ingredients': _ingredients.where((i) => i.trim().isNotEmpty).toList(),
      'instructions': _instructions.where((i) => i.trim().isNotEmpty).toList(),
      'tags': [_mealType],
      'rating': widget.recipe.rating,
      'reviewCount': widget.recipe.reviewCount,
      'userId': widget.recipe.userId,
    };

    context.read<RecipeBloc>().add(UpdateRecipe(widget.recipe.id, data));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recipe updated!', style: GoogleFonts.poppins()),
          backgroundColor: _primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text('Edit Recipe', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
        backgroundColor: _bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: () => _confirmDelete(context),
          ),
        ],
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildImagePreview(),
            const SizedBox(height: 24),
            _label('Recipe Name'),
            const SizedBox(height: 8),
            _field(_nameCtrl, 'Recipe name', validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            _label('Cuisine'),
            const SizedBox(height: 8),
            _field(_cuisineCtrl, 'e.g. Italian'),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Category'),
                const SizedBox(height: 8),
                _dropdown(_mealType, _mealTypes, (v) => setState(() => _mealType = v!)),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Difficulty'),
                const SizedBox(height: 8),
                _dropdown(_difficulty, _difficulties, (v) => setState(() => _difficulty = v!)),
              ])),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _numField(_prepCtrl, 'Prep (min)')),
              const SizedBox(width: 12),
              Expanded(child: _numField(_cookCtrl, 'Cook (min)')),
              const SizedBox(width: 12),
              Expanded(child: _numField(_servingsCtrl, 'Servings')),
            ]),
            const SizedBox(height: 16),
            _label('Calories per serving'),
            const SizedBox(height: 8),
            _numField(_calCtrl, 'e.g. 350'),
            const SizedBox(height: 24),
            _label('Ingredients'),
            const SizedBox(height: 8),
            _dynamicList(
              items: _ingredients,
              hint: 'e.g. 1 cup flour',
              onAdd: () => setState(() => _ingredients.add('')),
              onRemove: (i) => setState(() => _ingredients.removeAt(i)),
              onChange: (i, v) => _ingredients[i] = v,
            ),
            const SizedBox(height: 24),
            _label('Instructions'),
            const SizedBox(height: 8),
            _dynamicList(
              items: _instructions,
              hint: 'Step description...',
              numbered: true,
              onAdd: () => setState(() => _instructions.add('')),
              onRemove: (i) => setState(() => _instructions.removeAt(i)),
              onChange: (i, v) => _instructions[i] = v,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text('Update Recipe', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1.5),
      ),
      child: Stack(
        children: [
          if (_imageCtrl.text.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _imageCtrl.text.startsWith('http')
                  ? Image.network(_imageCtrl.text, width: double.infinity, height: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _imgPlaceholder())
                  : _imageCtrl.text.startsWith('data:image')
                      ? Image.memory(base64Decode(_imageCtrl.text.split(',').last), width: double.infinity, height: double.infinity, fit: BoxFit.cover)
                      : !kIsWeb && _imageCtrl.text.isNotEmpty
                          ? Image.file(File(_imageCtrl.text), width: double.infinity, height: double.infinity, fit: BoxFit.cover)
                          : _imgPlaceholder(),
            )
          else
            _imgPlaceholder(),
          Positioned(
            bottom: 10, right: 10,
            child: GestureDetector(
              onTap: () => _showImagePicker(context, _imageCtrl),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  Text('Change photo', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.image_outlined, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 6),
          Text('No image', style: GoogleFonts.poppins(color: const Color(0xFF888888), fontSize: 13)),
        ]),
      );

  void _showImageDialog() {
    showDialog(
      context: context,
      builder: (_) {
        final ctrl = TextEditingController(text: _imageCtrl.text);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Image URL', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
          content: TextField(controller: ctrl, decoration: InputDecoration(hintText: 'Paste image URL...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins(color: const Color(0xFF888888)))),
            ElevatedButton(
              onPressed: () { 
                _imageCtrl.text = ctrl.text; 
                setState(() {}); 
                Navigator.pop(context); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: _primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text('Apply', style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  void _showImagePicker(BuildContext context, TextEditingController ctrl) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: _bg,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Upload Photo', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: _primary),
              title: Text('Choose from Gallery', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              onTap: () async {
                Navigator.pop(context);
                final messenger = ScaffoldMessenger.maybeOf(context);
                try {
                  String? path;
                  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                    final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
                    path = picked?.path;
                  } else {
                    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                    if (result != null && result.files.isNotEmpty) {
                      final file = result.files.first;
                      if (kIsWeb) {
                        if (file.bytes != null) {
                          path = 'data:image/${file.extension ?? 'png'};base64,${base64Encode(file.bytes!)}';
                        }
                      } else {
                        path = file.path;
                        final bytes = file.bytes;
                        if ((path == null || path.isEmpty) && bytes != null) {
                          final tmp = await Directory.systemTemp.createTemp('picked_');
                          final tmpFile = File('${tmp.path}/picked_image_${DateTime.now().millisecondsSinceEpoch}.${file.extension ?? 'png'}');
                          await tmpFile.writeAsBytes(bytes);
                          path = tmpFile.path;
                        }
                      }
                    }
                  }
                  if (path != null && path.isNotEmpty) {
                    if (!mounted) return;
                    ctrl.text = path;
                    setState(() {});
                    // ignore: avoid_print
                    print('Picked image path: $path');
                    messenger?.showSnackBar(SnackBar(content: Text('Picked: ${path.split(Platform.pathSeparator).last}')));
                    if (!kIsWeb && !path.startsWith('http')) {
                      final f = File(path);
                      if (!f.existsSync()) {
                        messenger?.showSnackBar(
                          const SnackBar(content: Text('Selected image file not found')),
                        );
                      }
                    }
                  }
                } catch (e) {
                  // ignore
                  // ignore: avoid_print
                  print('Image pick error: $e');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.link_rounded, color: _primary),
              title: Text('Paste Image URL', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                _showImageDialog();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF555555)));

  Widget _field(TextEditingController ctrl, String hint, {String? Function(String?)? validator}) => TextFormField(
        controller: ctrl,
        validator: validator,
        style: GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );

  Widget _numField(TextEditingController ctrl, String label) => TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF888888)),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 2)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      );

  Widget _dropdown(String value, List<String> items, ValueChanged<String?> onChanged) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE8E8E8))),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: GoogleFonts.poppins(fontSize: 13)))).toList(),
            onChanged: onChanged,
            isExpanded: true,
          ),
        ),
      );

  Widget _dynamicList({
    required List<String> items,
    required String hint,
    required VoidCallback onAdd,
    required void Function(int) onRemove,
    required void Function(int, String) onChange,
    bool numbered = false,
  }) {
    return Column(
      children: [
        ...items.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                if (numbered)
                  Container(
                    width: 32, height: 32,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text('${e.key + 1}', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
                  ),
                Expanded(
                  child: TextFormField(
                    initialValue: e.value,
                    onChanged: (v) => onChange(e.key, v),
                    style: GoogleFonts.poppins(fontSize: 13),
                    maxLines: numbered ? 2 : 1,
                    decoration: InputDecoration(
                      hintText: hint,
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _primary, width: 1.5)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                ),
                if (items.length > 1)
                  IconButton(icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFFBBBBBB)), onPressed: () => onRemove(e.key)),
              ]),
            )),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: _primary),
          label: Text('Add ${numbered ? 'Step' : 'Ingredient'}', style: GoogleFonts.poppins(color: _primary, fontSize: 13)),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Recipe?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('This recipe will be permanently removed.', style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: GoogleFonts.poppins(color: const Color(0xFF888888)))),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text('Delete', style: GoogleFonts.poppins())),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<RecipeBloc>().add(DeleteRecipe(widget.recipe.id));
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }
}
