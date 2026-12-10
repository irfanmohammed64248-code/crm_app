
import '../model/lead_model.dart';
import '../service/lead_service.dart';

class LeadRepository {
  final LeadService _leadService;

  LeadRepository(this._leadService);

  Future<void> addLead(LeadModel lead) {
    return _leadService.addLead(lead);
  }

  Stream<List<LeadModel>> getLeads() {
    return _leadService.getLeads();
  }

  Future<void> updateLead(LeadModel lead) {
    return _leadService.updateLead(lead);
  }

  Future<void> deleteLead(String id) {
    return _leadService.deleteLead(id);
  }
}
