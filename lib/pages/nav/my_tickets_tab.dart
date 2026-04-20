import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qr_app/controllers/tickets_controller.dart';
import 'package:qr_app/models/ticket_model.dart';

class MyTicketsTab extends StatefulWidget {
  const MyTicketsTab({super.key});

  @override
  State<MyTicketsTab> createState() => _MyTicketsTabState();
}

class _MyTicketsTabState extends State<MyTicketsTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TicketsController _controller = Get.put(TicketsController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTicketList('active'),
                  _buildTicketList('used'),
                  _buildTicketList('canceled'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFF97316).withOpacity(0.4),
              ),
            ),
            child: const Icon(
              Icons.confirmation_num_rounded,
              color: Color(0xFFF97316),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Tickets',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'Your event passes',
                  style: TextStyle(color: Color(0xFF888888), fontSize: 12),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _controller.fetchTickets(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF2A2A2A)),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: Color(0xFF888888),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Obx(() {
      final active = _controller.activeTickets.length;
      final used = _controller.usedTickets.length;
      final canceled = _controller.canceledTickets.length;

      return Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A2A2A)),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: const Color(0xFFF97316),
            borderRadius: BorderRadius.circular(10),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF888888),
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.all(4),
          tabs: [
            Tab(text: 'Active ($active)'),
            Tab(text: 'Used ($used)'),
            Tab(text: 'Canceled ($canceled)'),
          ],
        ),
      );
    });
  }

  Widget _buildTicketList(String type) {
    return Obx(() {
      if (_controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFFF97316)),
        );
      }

      final List<Ticket> tickets = switch (type) {
        'active' => _controller.activeTickets,
        'used' => _controller.usedTickets,
        'canceled' => _controller.canceledTickets,
        _ => [],
      };

      if (tickets.isEmpty) {
        return _buildEmptyState(type);
      }

      return RefreshIndicator(
        color: const Color(0xFFF97316),
        onRefresh: _controller.fetchTickets,
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: tickets.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (ctx, i) => _buildTicketCard(tickets[i]),
        ),
      );
    });
  }

  Widget _buildEmptyState(String type) {
    final Map<String, Map<String, dynamic>> config = {
      'active': {
        'icon': Icons.confirmation_num_outlined,
        'title': 'No active tickets',
        'subtitle': 'Reserve an event from the Home tab',
      },
      'used': {
        'icon': Icons.check_circle_outline_rounded,
        'title': 'No used tickets yet',
        'subtitle': 'Attended events will appear here',
      },
      'canceled': {
        'icon': Icons.cancel_outlined,
        'title': 'No canceled tickets',
        'subtitle': 'Canceled tickets will appear here',
      },
    };

    final c = config[type]!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            c['icon'] as IconData,
            color: const Color(0xFF888888).withOpacity(0.4),
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            c['title'] as String,
            style: const TextStyle(color: Color(0xFF888888), fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            c['subtitle'] as String,
            style: const TextStyle(color: Color(0xFF555555), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(Ticket ticket) {
    return GestureDetector(
      onTap: () => _showTicketDetail(ticket),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2A2A2A)),
        ),
        child: Column(
          children: [
            // Event info header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // QR thumbnail
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ticket.code != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: QrImageView(
                              data: ticket.code!,
                              version: QrVersions.auto,
                              size: 64,
                              backgroundColor: Colors.white,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                            ),
                          )
                        : const Icon(Icons.qr_code, color: Colors.black),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.event?.name ?? 'Unknown Event',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        if (ticket.event?.date != null)
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 11,
                                color: Color(0xFF888888),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat(
                                  'EEE, dd MMM yyyy',
                                ).format(ticket.event!.date!),
                                style: const TextStyle(
                                  color: Color(0xFF888888),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 8),
                        _buildStatusBadge(ticket.status),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Dashed divider
            _buildDashedDivider(),
            // Ticket code + actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.qr_code_rounded,
                    size: 14,
                    color: Color(0xFF555555),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      ticket.shortCode,
                      style: const TextStyle(
                        color: Color(0xFF555555),
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Copy button
                      _actionButton(
                        icon: Icons.copy_rounded,
                        color: const Color(0xFF60A5FA),
                        onTap: () {
                          if (ticket.code != null) {
                            Clipboard.setData(
                              ClipboardData(text: ticket.code!),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Code copied!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                      if (ticket.isActive) ...[
                        const SizedBox(width: 8),
                        // Cancel button
                        _actionButton(
                          icon: Icons.close_rounded,
                          color: const Color(0xFFE05555),
                          onTap: () =>
                              _controller.showCancelDialog(context, ticket),
                        ),
                      ],
                      const SizedBox(width: 8),
                      // Expand button
                      _actionButton(
                        icon: Icons.open_in_full_rounded,
                        color: const Color(0xFFF97316),
                        onTap: () => _showTicketDetail(ticket),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final Map<String, Map<String, dynamic>> styles = {
      'active': {
        'color': const Color(0xFF4ADE80),
        'bg': const Color(0x1E4ADE80),
        'label': 'Active',
      },
      'used': {
        'color': const Color(0xFF60A5FA),
        'bg': const Color(0x1E60A5FA),
        'label': 'Used',
      },
      'canceled': {
        'color': const Color(0xFFE05555),
        'bg': const Color(0x1EE05555),
        'label': 'Canceled',
      },
    };

    final s = styles[status] ?? styles['active']!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: s['bg'] as Color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (s['color'] as Color).withOpacity(0.35)),
      ),
      child: Text(
        s['label'] as String,
        style: TextStyle(
          color: s['color'] as Color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace))
            .floor();
        return Row(
          children: List.generate(dashCount, (_) {
            return Container(
              width: dashWidth,
              height: 1,
              margin: const EdgeInsets.only(right: dashSpace),
              color: const Color(0xFF2A2A2A),
            );
          }),
        );
      },
    );
  }

  void _showTicketDetail(Ticket ticket) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _TicketDetailSheet(ticket: ticket),
    );
  }
}

// ── Full-screen ticket QR sheet ───────────────────────────────────────────────
class _TicketDetailSheet extends StatelessWidget {
  final Ticket ticket;

  const _TicketDetailSheet({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final event = ticket.event;

    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 40),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Event name
                  Text(
                    event?.name ?? 'Event Ticket',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (event?.date != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy').format(event!.date!),
                      style: const TextStyle(
                        color: Color(0xFF888888),
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // QR Code
                  if (ticket.code != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          QrImageView(
                            data: ticket.code!,
                            version: QrVersions.auto,
                            size: 220,
                            backgroundColor: Colors.white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black,
                            ),
                          ),
                          // Dimming overlay if used or canceled
                          if (!ticket.isActive)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ticket.isUsed
                                          ? const Color(0xFF60A5FA)
                                          : const Color(0xFFE05555),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      ticket.isUsed ? 'USED' : 'CANCELED',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Status badge
                  _buildStatusBadge(ticket.status),

                  const SizedBox(height: 20),

                  // Info rows
                  _buildInfoCard(ticket),

                  const SizedBox(height: 16),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: _actionBtn(
                          label: 'Copy Code',
                          icon: Icons.copy_rounded,
                          color: const Color(0xFF60A5FA),
                          onTap: () {
                            if (ticket.code != null) {
                              Clipboard.setData(
                                ClipboardData(text: ticket.code!),
                              );
                              Get.back();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Ticket code copied!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      if (ticket.isActive) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: _actionBtn(
                            label: 'Cancel',
                            icon: Icons.cancel_outlined,
                            color: const Color(0xFFE05555),
                            onTap: () {
                              Get.back();
                              final c = Get.find<TicketsController>();
                              c.showCancelDialog(context, ticket);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Ticket ticket) {
    final event = ticket.event;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        children: [
          if (event != null) ...[
            _infoRow('Event', event.name ?? '-'),
            _divider(),
            if (event.date != null)
              _infoRow(
                'Date',
                DateFormat('dd MMM yyyy, HH:mm').format(event.date!),
              ),
            _divider(),
            _infoRow('Capacity', '${event.maxReservation ?? '-'} seats'),
            _divider(),
          ],
          _infoRow(
            'Status',
            ticket.status.toUpperCase(),
            valueColor: switch (ticket.status) {
              'active' => const Color(0xFF4ADE80),
              'used' => const Color(0xFF60A5FA),
              _ => const Color(0xFFE05555),
            },
          ),
          if (ticket.checkedAt != null) ...[
            _divider(),
            _infoRow(
              'Checked in',
              DateFormat('dd MMM yyyy, HH:mm').format(ticket.checkedAt!),
              valueColor: const Color(0xFF60A5FA),
            ),
          ],
          if (ticket.createdAt != null) ...[
            _divider(),
            _infoRow(
              'Issued',
              DateFormat('dd MMM yyyy').format(ticket.createdAt!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF888888), fontSize: 13),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFF2A2A2A));

  Widget _buildStatusBadge(String status) {
    final Map<String, Map<String, dynamic>> styles = {
      'active': {
        'color': const Color(0xFF4ADE80),
        'bg': const Color(0x1E4ADE80),
        'label': 'Active — Ready to scan',
      },
      'used': {
        'color': const Color(0xFF60A5FA),
        'bg': const Color(0x1E60A5FA),
        'label': 'Used — Already checked in',
      },
      'canceled': {
        'color': const Color(0xFFE05555),
        'bg': const Color(0x1EE05555),
        'label': 'Canceled',
      },
    };

    final s = styles[status] ?? styles['active']!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: s['bg'] as Color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (s['color'] as Color).withOpacity(0.35)),
      ),
      child: Text(
        s['label'] as String,
        style: TextStyle(
          color: s['color'] as Color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
