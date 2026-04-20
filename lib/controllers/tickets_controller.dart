import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_app/models/ticket_model.dart';
import 'package:qr_app/providers/tickets_provider.dart';
import 'package:qr_app/utils/show_snack.dart';

class TicketsController extends GetxController {
  final TicketsProvider _provider = Get.put(TicketsProvider());

  RxBool isLoading = false.obs;
  RxList<Ticket> allTickets = <Ticket>[].obs;

  List<Ticket> get activeTickets =>
      allTickets.where((t) => t.isActive).toList();
  List<Ticket> get usedTickets => allTickets.where((t) => t.isUsed).toList();
  List<Ticket> get canceledTickets =>
      allTickets.where((t) => t.isCancelledStatus).toList();

  @override
  void onInit() {
    super.onInit();
    fetchTickets();
  }

  Future<void> fetchTickets() async {
    isLoading(true);
    try {
      final res = await _provider.getMyTickets();
      if (res.isOk) {
        final List data = res.body['data'] ?? [];
        allTickets.value = data.map((e) => Ticket.fromJson(e)).toList();
      } else {
        throw res.body['message'] ?? 'Failed to load tickets';
      }
    } catch (e) {
      ShowSnack.error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> cancelTicket(Ticket ticket) async {
    try {
      final res = await _provider.cancelTicket(ticket.id!);
      if (res.isOk) {
        ShowSnack.success('Ticket canceled');
        await fetchTickets();
      } else {
        throw res.body['message'] ?? 'Failed to cancel ticket';
      }
    } catch (e) {
      ShowSnack.error(e.toString());
    }
  }

  void showCancelDialog(BuildContext context, Ticket ticket) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Cancel Ticket',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Cancel your ticket for "${ticket.event?.name ?? 'this event'}"?\nThis cannot be undone.',
          style: const TextStyle(color: Color(0xFF888888)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No', style: TextStyle(color: Color(0xFF888888))),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              cancelTicket(ticket);
            },
            child: const Text(
              'Cancel Ticket',
              style: TextStyle(
                color: Color(0xFFE05555),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
