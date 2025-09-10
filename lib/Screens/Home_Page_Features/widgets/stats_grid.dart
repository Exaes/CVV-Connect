import 'package:flutter/material.dart';

class StatsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildStatsCard(
          icon: Icons.book_outlined,
          title: 'Courses',
          value: '6',
          color: Colors.blue[600]!,
        ),
        _buildStatsCard(
          icon: Icons.assignment_turned_in_outlined,
          title: 'Assignments',
          value: '12',
          color: Colors.green[600]!,
        ),
        _buildStatsCard(
          icon: Icons.grade_outlined,
          title: 'GPA',
          value: '3.8',
          color: Colors.orange[600]!,
        ),
        _buildStatsCard(
          icon: Icons.schedule_outlined,
          title: 'Attendance',
          value: '92%',
          color: Colors.purple[600]!,
        ),
      ],
    );
  }

  Widget _buildStatsCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.black54)),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
