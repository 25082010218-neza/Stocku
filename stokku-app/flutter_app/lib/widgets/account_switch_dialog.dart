import "package:flutter/material.dart";
import "../core/roles/app_role.dart";

/// Dialog pergantian akun / peran pengguna secara cepat.
Future<void> showAccountSwitchDialog({
  required BuildContext context,
  required AppRole currentRole,
  required ValueChanged<AppRole> onSwitchRole,
}) {
  const orderedRoles = [AppRole.manager, AppRole.admin, AppRole.gudang];

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        "Pilih Akun",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < orderedRoles.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _RoleListTile(
                role: orderedRoles[i],
                isSelected: currentRole == orderedRoles[i],
                onTap: () {
                  Navigator.pop(ctx);
                  onSwitchRole(orderedRoles[i]);
                },
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _RoleListTile extends StatelessWidget {
  const _RoleListTile({
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final AppRole role;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: isSelected,
      selectedTileColor: role.avatarBgColor,
      leading: CircleAvatar(
        backgroundColor: role.avatarBgColor,
        child: Text(
          role.defaultInitials,
          style: TextStyle(
            color: role.avatarFgColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        role.defaultUserName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(role.displayName),
      trailing: isSelected ? Icon(Icons.check, color: role.avatarFgColor) : null,
      onTap: onTap,
    );
  }
}
