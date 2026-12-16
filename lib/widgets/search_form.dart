import 'package:material_ui/material_ui.dart';

/// Reglas de validación del buscador (separadas para poder probarlas).
class SearchFormValidator {
  static final _onlyLetters = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ ]+$');

  /// Devuelve un mensaje de error o null si el texto es válido.
  static String? validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe el nombre de una receta';
    if (text.length < 3) return 'Escribe al menos 3 caracteres';
    if (!_onlyLetters.hasMatch(text)) return 'Usa solo letras y espacios';
    return null;
  }
}

/// Formulario de búsqueda de recetas con validación.
///
/// Reglas: (1) no puede estar vacío, (2) mínimo 3 caracteres,
/// (3) solo letras y espacios.
class SearchForm extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  const SearchForm({super.key, required this.onSearch, required this.onClear});

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      widget.onSearch(_controller.text.trim());
    }
  }

  void _clear() {
    _controller.clear();
    _formKey.currentState!.reset();
    widget.onClear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          validator: SearchFormValidator.validate,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Buscar receta (en inglés, ej. chicken)',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Limpiar',
                  icon: const Icon(Icons.clear),
                  onPressed: _clear,
                ),
                IconButton(
                  tooltip: 'Buscar',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
