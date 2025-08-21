import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/delivery_boy_model.dart';
import '../repository/delivery_boy_repository.dart';

// Provider for DeliveryBoyRepository
final deliveryBoyRepositoryProvider = Provider<DeliveryBoyRepository>((ref) {
  return DeliveryBoyRepository();
});

// StreamProvider to get list of delivery boys from Firestore
final deliveryBoyListProvider = StreamProvider<List<DeliveryBoy>>((ref) {
  return ref.read(deliveryBoyRepositoryProvider).getDeliveryBoysStream();
});

// Provider for toggling availability
final toggleDeliveryBoyAvailabilityProvider = Provider((ref) {
  return (String agentId, bool isAvailable) async {
    await ref.read(deliveryBoyRepositoryProvider).toggleAvailability(agentId, isAvailable);
  };
});

// Provider for adding a new delivery boy
final addDeliveryBoyProvider = Provider((ref) {
  return (DeliveryBoy deliveryBoy) async {
    await ref.read(deliveryBoyRepositoryProvider).addDeliveryBoy(deliveryBoy);
  };
});

// Provider for updating delivery boy
final updateDeliveryBoyProvider = Provider((ref) {
  return (String agentId, Map<String, dynamic> updates) async {
    await ref.read(deliveryBoyRepositoryProvider).updateDeliveryBoy(agentId, updates);
  };
});

// Provider for deleting delivery boy
final deleteDeliveryBoyProvider = Provider((ref) {
  return (String agentId) async {
    await ref.read(deliveryBoyRepositoryProvider).deleteDeliveryBoy(agentId);
  };
});
