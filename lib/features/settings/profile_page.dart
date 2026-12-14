import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme/neo_theme.dart';
import '../../shared/neo_components.dart';
import '../../shared/neo_feedback.dart';
import '../backup/backup_page.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _name = TextEditingController(), _note = TextEditingController();
  bool _loading = true, _saving = false, _failed = false;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _failed = false; });
    try {
      final profile = await ref.read(appSettingsRepositoryProvider).profile();
      if (!mounted) return;
      _name.text = profile.name; _note.text = profile.note;
    } catch (_) { if (mounted) { setState(() => _failed = true); } }
    finally { if (mounted) { setState(() => _loading = false); } }
  }
  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(appSettingsRepositoryProvider).saveProfile(name: _name.text, note: _note.text);
      ref.invalidate(localProfileProvider);
      if (mounted) { showNeoMessage(context, 'Profil tersimpan di perangkat.'); }
    } catch (error) { if (mounted) { showNeoMessage(context, friendlyError(error)); } }
    finally { if (mounted) { setState(() => _saving = false); } }
  }
  @override
  void dispose() { _name.dispose(); _note.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('PROFIL')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : _failed ? Center(child: NeoErrorCard(onRetry: _load)) : ListView(padding: const EdgeInsets.all(16), children: [
      NeoCard(color: NeoPalette.of(context).primary, child: const Text('Nama panggilan dan catatan di bawah tetap lokal dan ikut backup. Profil Google terpisah dari profil lokal.')),
      const SizedBox(height: 14),
      NeoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(controller: _name, maxLength: 100, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama panggilan (opsional)')),
        const SizedBox(height: 12),
        TextField(controller: _note, maxLength: 500, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Catatan profil (opsional)')),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined), label: Text(_saving ? 'Menyimpan...' : 'Simpan profil')),
      ])),
      const SizedBox(height: 14),
      _GoogleProfile(),
    ]));
}

class _GoogleProfile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drive = ref.watch(googleDriveBackupProvider);
    final account = drive.account;
    return NeoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('AKUN GOOGLE', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      if (account != null) ...[
        Text(account.displayName ?? 'Akun Google', style: Theme.of(context).textTheme.titleMedium),
        Text(account.email),
      ] else const Text('Masuk untuk backup otomatis ke Google Drive.'),
      const SizedBox(height: 8),
      Text(drive.status),
      const SizedBox(height: 8),
      const Text('Backup dibuat saat aplikasi terbuka dan ada koneksi; bukan sinkronisasi langsung. File JSON dan foto tidak dienkripsi tambahan. Restore hanya ke database kosong.'),
      const SizedBox(height: 12),
      if (account == null)
        FilledButton.icon(onPressed: drive.busy ? null : () async {
          final confirmed = await confirmNeoAction(context,
            title: 'Aktifkan backup Google Drive?',
            message: 'Backup data keuangan, habit dan foto akan diunggah ke Google Drive akun yang dipilih. File tidak memiliki enkripsi tambahan. Backup dibuat saat aplikasi terbuka dan tidak menggabungkan data.',
            confirmLabel: 'Masuk Google');
          if (confirmed) await drive.signIn();
        }, icon: const Icon(Icons.account_circle_outlined), label: const Text('Masuk Google'))
      else Wrap(spacing: 8, children: [
        if (!drive.driveAuthorized)
          OutlinedButton(onPressed: drive.busy ? null : drive.requestDriveAccess, child: const Text('Berikan izin Drive'))
        else
          OutlinedButton(onPressed: drive.busy ? null : drive.upload, child: const Text('Backup sekarang')),
        TextButton(onPressed: drive.busy ? null : drive.signOut, child: const Text('Keluar Google')),
      ]),
      if (account == null) TextButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupPage())),
        icon: const Icon(Icons.backup_outlined), label: const Text('Backup manual melalui Drive'),
      ),
    ]));
  }
}
