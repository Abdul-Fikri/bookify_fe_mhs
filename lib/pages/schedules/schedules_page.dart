import 'package:material_ui/material_ui.dart';

import 'availability_tab.dart';
import 'business_hours_tab.dart';
import 'days_off_tab.dart';

class SchedulesPage extends StatelessWidget {
  const SchedulesPage({super.key, required this.businessId});

  final int businessId;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Schedule & Availability'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Jam Operasional'),
              Tab(text: 'Hari Libur'),
              Tab(text: 'Ketersediaan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BusinessHoursTab(businessId: businessId),
            DaysOffTab(businessId: businessId),
            AvailabilityTab(businessId: businessId),
          ],
        ),
      ),
    );
  }
}
