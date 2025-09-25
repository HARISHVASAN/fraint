import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/patient_provider.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/stats_card.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Consumer<PatientProvider>(
          builder: (context, patientProvider, child) {
            final patients = patientProvider.patients;
            
            // Calculate statistics
            final totalPatients = patients.length;
            final malePatients = patients.where((p) => p.gender.toLowerCase() == 'male').length;
            final femalePatients = patients.where((p) => p.gender.toLowerCase() == 'female').length;
            final childrenUnder5 = patients.where((p) => p.age < 5).length;
            final pregnantWomen = patients.where((p) => 
              p.gender.toLowerCase() == 'female' && 
              p.age >= 15 && 
              p.age <= 45
            ).length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Overview Cards
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Total Patients',
                          value: totalPatients.toString(),
                          icon: Icons.people,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          title: 'Children (<5)',
                          value: childrenUnder5.toString(),
                          icon: Icons.child_care,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Male',
                          value: malePatients.toString(),
                          icon: Icons.male,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          title: 'Female',
                          value: femalePatients.toString(),
                          icon: Icons.female,
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Pregnant Women',
                          value: pregnantWomen.toString(),
                          icon: Icons.pregnant_woman,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          title: 'Sync Status',
                          value: '${patients.where((p) => p.syncStatus == 1).length}/${totalPatients}',
                          icon: Icons.sync,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Health Status Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Health Status Summary',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (totalPatients == 0)
                          const Center(
                            child: Text('No patients registered yet'),
                          )
                        else
                          Column(
                            children: [
                              _buildHealthStatusItem(
                                'Total Registered',
                                totalPatients.toString(),
                                Icons.people,
                                AppColors.primary,
                              ),
                              const SizedBox(height: 8),
                              _buildHealthStatusItem(
                                'Children Under 5',
                                childrenUnder5.toString(),
                                Icons.child_care,
                                Colors.orange,
                              ),
                              const SizedBox(height: 8),
                              _buildHealthStatusItem(
                                'Pregnant Women',
                                pregnantWomen.toString(),
                                Icons.pregnant_woman,
                                Colors.purple,
                              ),
                              const SizedBox(height: 8),
                              _buildHealthStatusItem(
                                'Synced Records',
                                '${patients.where((p) => p.syncStatus == 1).length}/${totalPatients}',
                                Icons.sync,
                                Colors.green,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHealthStatusItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}


