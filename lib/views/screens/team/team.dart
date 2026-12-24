import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/team_dialog.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/models/user_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/app_enums.dart';

/// Managers and delivery people, for the admin only.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final _auth = Get.find<AuthController>();
  final _search = TextEditingController();
  late final Worker _accountWatcher;

  /// Null while loading.
  List<UserModel>? _team;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _accountWatcher = ever(_auth.currentUser, (_) {
      setState(() => _team = null);
      _load();
    });
    _load();
  }

  @override
  void dispose() {
    _accountWatcher.dispose();
    _search.dispose();
    super.dispose();
  }

  /// People whose name, email or role has the searched text.
  List<UserModel> get _found {
    final text = _search.text.trim().toLowerCase();
    return [
      for (final person in _team ?? const <UserModel>[])
        if ('${person.name} ${person.email} ${person.role.label}'
            .toLowerCase()
            .contains(text))
          person,
    ];
  }

  Future<void> _load() async {
    if (!_auth.isOwner) return;
    try {
      final list = await ApiService.getTeam();
      if (!mounted || !_auth.isOwner) return;
      setState(() {
        _error = null;
        _team = [
          for (final item in list)
            UserModel.fromJson(item as Map<String, dynamic>),
        ];
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _save(Future<void> Function() change, String done) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await change();
      AppMessage.success('Team', done);
    } on ApiException catch (e) {
      AppMessage.error('Not saved', e.message);
    }
    await _load();
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _add() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => const AddPersonDialog(),
    );
    if (added != true || !mounted) return;
    // Otherwise the search could hide the new person.
    _search.clear();
    await _load();
  }

  Future<void> _editName(UserModel person) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(name: person.name),
    );
    if (name == null || name == person.name || !mounted) return;
    await _save(
      () => ApiService.setTeamName(person.id, name),
      'The name is changed to $name.',
    );
  }

  Future<void> _delete(UserModel person) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove ${person.name} from the team?'),
        content: const Text(
          'They cannot see orders or change the shop any more. Their account '
          'stays as a normal customer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await _save(
      () => ApiService.setRole(person.email, UserRole.customer.name),
      '${person.name} is removed.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      showAnnouncement: false,
      showFooter: false,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 64 : 16,
            vertical: 32,
          ),
          child: Obx(
            () => _auth.isOwner
                ? _page(context, isWide)
                : const Text(
                    'Sign in as admin to see the team.',
                    style: AppTextStyles.body,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _page(BuildContext context, bool isWide) {
    final team = _team;
    final error = _error;
    final found = _found;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Team',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _load,
              icon: const Icon(Icons.refresh),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('ADD PERSON'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search name, email or role',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        onPressed: () => setState(_search.clear),
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: AppColors.surface,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(error, style: const TextStyle(color: Colors.redAccent)),
          ),
        if (team == null) ...[
          if (error == null) const Text('Loading...', style: AppTextStyles.body),
        ] else if (team.isEmpty)
          const Text(
            'Nobody yet. Click ADD PERSON to add a manager or a delivery '
            'person.',
            style: AppTextStyles.body,
          )
        else if (found.isEmpty)
          const Text('Nobody found.', style: AppTextStyles.body)
        else ...[
          if (isWide) _table(found) else ...found.map(_card),
          const SizedBox(height: 12),
          Text(
            '${found.length} of ${team.length} people',
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );
  }

  Widget _table(List<UserModel> people) {
    const heading = TextStyle(fontWeight: FontWeight.w600);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: FixedColumnWidth(80),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(4),
          3: FixedColumnWidth(220),
          4: FixedColumnWidth(140),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.divider),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(color: AppColors.goldLight),
            children: [
              for (final title in ['No.', 'Name', 'Email', 'Role', 'Actions'])
                _cell(Text(title, style: heading)),
            ],
          ),
          for (final (index, person) in people.indexed)
            TableRow(
              key: ValueKey(person.id),
              children: [
                _cell(Text('${index + 1}')),
                _cell(Text(person.name, style: heading)),
                _cell(SelectableText(person.email)),
                _cell(_roleChoice(person)),
                _cell(_actions(person)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Align(alignment: Alignment.centerLeft, child: child),
      );

  /// A phone is too narrow for the table.
  Widget _card(UserModel person) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(person.email, style: AppTextStyles.caption),
                const SizedBox(height: 8),
                _roleChoice(person),
              ],
            ),
          ),
          _actions(person),
        ],
      ),
    );
  }

  Widget _roleChoice(UserModel person) {
    return DropdownButton<UserRole>(
      value: person.role,
      isDense: true,
      items: [
        for (final role in teamRoles.keys)
          DropdownMenuItem(value: role, child: Text(role.label)),
      ],
      onChanged: _saving
          ? null
          : (role) {
              if (role == null || role == person.role) return;
              _save(
                () => ApiService.setRole(person.email, role.name),
                '${person.name} is now: ${role.label}.',
              );
            },
    );
  }

  Widget _actions(UserModel person) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Edit name',
          onPressed: _saving ? null : () => _editName(person),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Delete',
          onPressed: _saving ? null : () => _delete(person),
          icon: const Icon(Icons.delete_outline, color: Color(0xFFC62828)),
        ),
      ],
    );
  }
}