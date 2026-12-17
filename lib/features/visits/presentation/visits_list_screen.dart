import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../domain/visit.dart';
import 'visit_form_screen.dart';
import 'visits_controller.dart';

const _ink = Color(0xFF183532);
const _teal = Color(0xFF3D7681);

class VisitsListScreen extends StatefulWidget {
  const VisitsListScreen({super.key, required this.controller});
  final VisitsController controller;
  @override
  State<VisitsListScreen> createState() => _VisitsListScreenState();
}

class _VisitsListScreenState extends State<VisitsListScreen> {
  VisitsController get c => widget.controller;
  @override
  void initState() { super.initState(); c.addListener(_refresh); }
  @override
  void dispose() { c.removeListener(_refresh); super.dispose(); }
  void _refresh() { if (mounted) setState(() {}); }

  @override
  Widget build(BuildContext context) {
    final visits = c.todaysVisits;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 22,
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('FIELD NOTES', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800, color: _teal)),
          SizedBox(height: 2), Text('Today’s visits', style: TextStyle(fontWeight: FontWeight.w800, color: _ink, fontSize: 22)),
        ]),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => c.setOnline(!c.online),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(
              color: c.online ? const Color(0xFFE5F3EE) : const Color(0xFFFFEEE6), borderRadius: BorderRadius.circular(24)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle, size: 9, color: c.online ? const Color(0xFF31876A) : const Color(0xFFCB7443)),
                const SizedBox(width: 7), Text(c.online ? 'Online' : 'Offline', style: TextStyle(fontWeight: FontWeight.w700, color: c.online ? const Color(0xFF286F58) : const Color(0xFFAA5934))),
              ]),
            ),
          )))
        ],
      ),
      body: c.loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
        onRefresh: c.syncPending,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 112), children: [
          _SummaryCard(count: visits.length, pending: c.pendingCount, online: c.online),
          const SizedBox(height: 24),
          Row(children: [const Text('VISIT LOG', style: TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w800, color: _ink)), const Spacer(), Text('${visits.length} today', style: const TextStyle(color: Color(0xFF77837F), fontSize: 13))]),
          const SizedBox(height: 12),
          if (c.syncError != null) _SyncError(message: c.syncError!, onRetry: c.syncPending),
          if (visits.isEmpty) const _EmptyState() else ...visits.map((v) => _VisitCard(visit: v)),
          const SizedBox(height: 10),
          Center(child: Text(c.online ? (c.syncing ? 'Syncing your visits…' : 'Pull down to sync') : 'Saved on this device · syncs when online', style: const TextStyle(fontSize: 12, color: Color(0xFF89938F)))),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VisitFormScreen(controller: c)));
        },
        backgroundColor: _ink, foregroundColor: Colors.white,
        icon: const Icon(Icons.add), label: const Text('Log a visit', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.count, required this.pending, required this.online});
  final int count, pending; final bool online;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [_ink, Color(0xFF285C58)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('YOUR FIELD DAY', style: TextStyle(color: Color(0xFFB6D9CE), fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1.4)),
        const SizedBox(height: 8), Text('$count ${count == 1 ? 'shop' : 'shops'} visited', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22)),
        const SizedBox(height: 8), Row(children: [Icon(pending == 0 ? Icons.check_circle : Icons.cloud_upload_outlined, size: 15, color: const Color(0xFFB6D9CE)), const SizedBox(width: 6), Text(pending == 0 ? 'Everything is up to date' : '$pending waiting to sync', style: const TextStyle(color: Color(0xFFD0E5DF), fontSize: 13))]),
      ])),
      Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), shape: BoxShape.circle), child: Icon(online ? Icons.wifi : Icons.wifi_off, color: Colors.white, size: 23)),
    ]),
  );
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});
  final Visit visit;
  @override
  Widget build(BuildContext context) {
    final outcomeColor = switch (visit.outcome) { VisitOutcome.sale => const Color(0xFF31876A), VisitOutcome.followUp => const Color(0xFFB57A28), VisitOutcome.noSale => const Color(0xFF7A8581) };
    return Container(margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE9EEEC))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (visit.photoPath != null && File(visit.photoPath!).existsSync()) ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(visit.photoPath!), width: 58, height: 58, fit: BoxFit.cover)) else Container(width: 52, height: 52, decoration: BoxDecoration(color: const Color(0xFFEAF2EF), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.storefront_outlined, color: _teal)),
      const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(visit.shopName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _ink))), Text(_time(visit.createdAt), style: const TextStyle(fontSize: 12, color: Color(0xFF89938F)))]),
        const SizedBox(height: 6), Text(visit.outcome.label, style: TextStyle(color: outcomeColor, fontWeight: FontWeight.w700, fontSize: 13)),
        if (visit.note.isNotEmpty) ...[const SizedBox(height: 5), Text(visit.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF727E7A), fontSize: 13))],
        const SizedBox(height: 8), Row(children: [Icon(visit.synced ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined, size: 14, color: visit.synced ? const Color(0xFF31876A) : const Color(0xFFB57A28)), const SizedBox(width: 5), Text(visit.synced ? 'Synced' : 'Saved · pending sync', style: TextStyle(fontSize: 11, color: visit.synced ? const Color(0xFF31876A) : const Color(0xFFB57A28), fontWeight: FontWeight.w600))]),
      ])),
    ]));
  }
  String _time(DateTime date) { final hour = date.hour % 12 == 0 ? 12 : date.hour % 12; return '$hour:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}'; }
}

class _SyncError extends StatelessWidget {
  const _SyncError({required this.message, required this.onRetry});
  final String message; final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF1EB), borderRadius: BorderRadius.circular(13)), child: Row(children: [Expanded(child: Text(message, style: const TextStyle(color: Color(0xFFA4522F), fontSize: 13))), TextButton(onPressed: onRetry, child: const Text('Retry'))]));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.fromLTRB(28, 34, 28, 34), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE9EEEC))), child: const Column(children: [Icon(Icons.store_mall_directory_outlined, size: 42, color: Color(0xFF78A39A)), SizedBox(height: 12), Text('Your day starts here', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _ink)), SizedBox(height: 5), Text('Log your first shop visit. It’s saved on your phone, even without signal.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF77837F), height: 1.45))]));
}
