import 'package:flutter/material.dart';
import '../theme/palettes.dart';

enum UiStatus { offer, pickup, deliver, done, cancelled, pending, arrange }

UiStatus courierStatus(String s) {
  switch (s) {
    case 'PENDING_PAYMENT':
    case 'PENDING_OWNER': return UiStatus.offer;
    case 'ARRANGING':
    case 'READY_FOR_PICKUP': return UiStatus.pickup;
    case 'OUT_FOR_DELIVERY': return UiStatus.deliver;
    case 'COMPLETED': return UiStatus.done;
    default: return UiStatus.cancelled;
  }
}

UiStatus clientStatus(String s) {
  switch (s) {
    case 'PENDING_PAYMENT':
    case 'PENDING_OWNER': return UiStatus.pending;
    case 'ARRANGING':
    case 'READY_FOR_PICKUP': return UiStatus.arrange;
    case 'OUT_FOR_DELIVERY': return UiStatus.deliver;
    case 'COMPLETED': return UiStatus.done;
    default: return UiStatus.cancelled;
  }
}

class StatusMeta {
  final String label; final IconData icon;
  final Color Function(Violet) bg, ink;
  const StatusMeta(this.label, this.icon, this.bg, this.ink);
}

final statusMeta = <UiStatus, StatusMeta>{
  UiStatus.offer: StatusMeta('Operan', Icons.bolt, (p) => p.offerBg, (p) => p.offerInk),
  UiStatus.pickup: StatusMeta('Ambil', Icons.storefront, (p) => p.pickupBg, (p) => p.pickupInk),
  UiStatus.deliver: StatusMeta('Diantar', Icons.pedal_bike, (p) => p.deliverBg, (p) => p.deliverInk),
  UiStatus.done: StatusMeta('Selesai', Icons.check, (p) => p.doneBg, (p) => p.doneInk),
  UiStatus.cancelled: StatusMeta('Batal', Icons.close, (p) => p.cancelBg, (p) => p.cancelInk),
  UiStatus.pending: StatusMeta('Menunggu', Icons.schedule, (p) => p.offerBg, (p) => p.offerInk),
  UiStatus.arrange: StatusMeta('Dirangkai', Icons.local_florist, (p) => p.pickupBg, (p) => p.pickupInk),
};

/// Badge gaya Owner (Baru / Diproses / Dikirim / Selesai / Batal).
({String label, Color bg, Color ink}) ownerBadge(String s) {
  switch (s) {
    case 'PENDING_PAYMENT':
    case 'PENDING_OWNER': return (label: 'Baru', bg: Bloom.orangeSoft, ink: Bloom.orange);
    case 'ARRANGING':
    case 'READY_FOR_PICKUP': return (label: 'Diproses', bg: Bloom.blueSoft, ink: Bloom.blue);
    case 'OUT_FOR_DELIVERY': return (label: 'Dikirim', bg: Bloom.light, ink: Bloom.dark);
    case 'COMPLETED': return (label: 'Selesai', bg: Bloom.greenSoft, ink: Bloom.green);
    default: return (label: 'Batal', bg: Bloom.redSoft, ink: Bloom.red);
  }
}