import 'package:flutter/material.dart';

class WeatherSearchBar extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final List<String> suggestions;
  final bool enabled;

  const WeatherSearchBar({
    super.key,
    required this.formKey,
    required this.controller,
    required this.onSearch,
    required this.suggestions,
    this.enabled = true,
  });

  @override
  State<WeatherSearchBar> createState() => _WeatherSearchBarState();
}

class _WeatherSearchBarState extends State<WeatherSearchBar> {
  void _submit() {
    if (!widget.enabled || !widget.formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSearch(widget.controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: widget.controller,
            readOnly: !widget.enabled,
            textInputAction: TextInputAction.search,
            textCapitalization: TextCapitalization.words,
            onFieldSubmitted: (_) => _submit(),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Saisissez un nom de ville.'
                : null,
            decoration: InputDecoration(
              labelText: 'Ville',
              hintText: 'Ex. Cotonou ou Paris, FR',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller,
                builder: (context, value, child) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: 'Effacer la ville',
                    onPressed: widget.enabled ? widget.controller.clear : null,
                    icon: const Icon(Icons.close),
                  );
                },
              ),
              filled: true,
              fillColor: const Color(0xFFF2F7FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              errorStyle: const TextStyle(color: Color(0xFFFFDBD7)),
            ),
          ),
          if (widget.suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final city in widget.suggestions)
                    ActionChip(
                      avatar: const Icon(Icons.history, size: 16),
                      label: Text(city, overflow: TextOverflow.ellipsis),
                      backgroundColor: const Color(0xFFE2EDF8),
                      onPressed: widget.enabled
                          ? () {
                              widget.controller.text = city;
                              _submit();
                            }
                          : null,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: widget.enabled ? _submit : null,
            icon: const Icon(Icons.search, size: 20),
            label: const Text('Obtenir la météo'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: const Color(0xFFB8E9FC),
              foregroundColor: const Color(0xFF12344A),
              disabledBackgroundColor: const Color(0xFFACBFD0),
              disabledForegroundColor: const Color(0xFF30455B),
            ),
          ),
        ],
      ),
    );
  }
}

class WeatherDetailCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const WeatherDetailCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      color: const Color(0xFFF0F5FB),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 21),
            const SizedBox(height: 7),
            Text(label, style: textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(
              value,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherInitialWidget extends StatelessWidget {
  const WeatherInitialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WeatherStateCard(
      icon: Icon(Icons.travel_explore, size: 40, color: Color(0xFF246188)),
      title: 'Recherchez une ville',
      message: 'Consultez ses conditions météo actuelles.',
    );
  }
}

class WeatherLoadingWidget extends StatelessWidget {
  const WeatherLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: const _WeatherStateCard(
        icon: SizedBox.square(
          dimension: 34,
          child: CircularProgressIndicator(),
        ),
        title: 'Chargement de la météo…',
      ),
    );
  }
}

class WeatherErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const WeatherErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: _WeatherStateCard(
        icon: Icon(
          Icons.cloud_off_outlined,
          size: 38,
          color: Theme.of(context).colorScheme.error,
        ),
        title: 'Impossible de récupérer la météo',
        message: message,
        action: OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Réessayer'),
        ),
      ),
    );
  }
}

class _WeatherStateCard extends StatelessWidget {
  final Widget icon;
  final String title;
  final String? message;
  final Widget? action;

  const _WeatherStateCard({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      color: const Color(0xFFF7FAFE),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        child: Column(
          children: [
            icon,
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}
