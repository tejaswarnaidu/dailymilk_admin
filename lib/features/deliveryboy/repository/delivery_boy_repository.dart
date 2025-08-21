import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/delivery_boy_model.dart';

class DeliveryBoyRepository {
  final _db = FirebaseFirestore.instance.collection('agent_users');

  Stream<List<DeliveryBoy>> getDeliveryBoysStream() {
    return _db.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return DeliveryBoy.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> toggleAvailability(String agentId, bool isAvailable) async {
    await _db.doc(agentId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addDeliveryBoy(DeliveryBoy deliveryBoy) async {
    // Generate a new ID if not provided
    String id = deliveryBoy.id.isEmpty 
        ? 'agent_${DateTime.now().millisecondsSinceEpoch}' 
        : deliveryBoy.id;
    
    // Create delivery boy with proper timestamps
    final deliveryBoyWithTimestamps = deliveryBoy.copyWith(
      id: id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    await _db.doc(id).set(deliveryBoyWithTimestamps.toMap());
  }

  Future<void> updateDeliveryBoy(String agentId, Map<String, dynamic> updates) async {
    await _db.doc(agentId).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteDeliveryBoy(String agentId) async {
    await _db.doc(agentId).delete();
  }

  Future<DeliveryBoy?> getDeliveryBoyById(String agentId) async {
    final doc = await _db.doc(agentId).get();
    if (doc.exists) {
      return DeliveryBoy.fromMap(doc.data()!, doc.id);
    }
    return null;
  }
}