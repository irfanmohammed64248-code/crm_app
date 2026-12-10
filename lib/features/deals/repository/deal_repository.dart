
import 'package:crm_app/features/deals/services/deal_service.dart';

import '../model/deal_model.dart';


class DealRepository {
  final DealService _dealService;

  DealRepository(this._dealService);

  // Add Deal
  Future<void> addDeal(DealModel deal) {
    return _dealService.addDeal(deal);
  }

  // Get Deals
  Stream<List<DealModel>> getDeals() {
    return _dealService.getDeals();
  }

  // Update Deal
  Future<void> updateDeal(DealModel deal) {
    return _dealService.updateDeal(deal);
  }

  // Delete Deal
  Future<void> deleteDeal(String id) {
    return _dealService.deleteDeal(id);
  }
}
