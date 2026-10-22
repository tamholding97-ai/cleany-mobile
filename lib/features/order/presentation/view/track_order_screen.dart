import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_eta_header.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_map_section.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_service_summary.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_timeline.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key, required this.order});

  final Order order;

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  bool _mapExpanded = false;

  void _toggleMap() {
    setState(() => _mapExpanded = !_mapExpanded);
  }

  void _collapseMap() {
    if (_mapExpanded) setState(() => _mapExpanded = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_mapExpanded,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop && _mapExpanded) {
          setState(() => _mapExpanded = false);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              if (_mapExpanded) {
                _collapseMap();
              } else {
                Get.back();
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Color(0xFF1F2937),
            ),
          ),
          title: Text(
            _mapExpanded ? 'MAP'.tr : 'TRACK ORDER'.tr,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final mapHeight =
                _mapExpanded ? constraints.maxHeight : 240.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: mapHeight,
                  child: TrackOrderMapSection(
                    order: widget.order,
                    expanded: _mapExpanded,
                    onMapTap: _toggleMap,
                  ),
                ),
                if (!_mapExpanded)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Transform.translate(
                        offset: const Offset(0, -24),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x0D000000),
                                blurRadius: 12,
                                offset: Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Gap(10),
                                TrackOrderEtaHeader(order: widget.order),
                                const Gap(20),
                                TrackOrderTimeline(order: widget.order),
                                const Gap(70),
                                TrackOrderServiceSummary(order: widget.order),
                                const Gap(24),
                                const Gap(22),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
