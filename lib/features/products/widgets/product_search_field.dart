import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';

class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    required this.text,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(ProductSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted(),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: AppStrings.searchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: widget.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: AppStrings.clearSearch,
                onPressed: () => widget.onChanged(''),
              ),
      ),
    );
  }
}
