import 'package:flutter/material.dart';

class GateAccessCard extends StatefulWidget {
  @override
  _GateAccessCardState createState() => _GateAccessCardState();
}

class _GateAccessCardState extends State<GateAccessCard> {
  bool isGateOpen = true; // This would come from your backend/API

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isGateOpen
              ? [Color(0xFFE8F5E8), Color(0xFFF1F8E9)]
              : [Color(0xFFFFEBEE), Color(0xFFFCE4EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isGateOpen ? Colors.green[100]! : Colors.red[100]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isGateOpen ? Colors.green[100] : Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isGateOpen ? Icons.lock_open : Icons.lock,
                  color: isGateOpen ? Colors.green[700] : Colors.red[700],
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus Gate Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      isGateOpen ? 'Currently Open' : 'Currently Closed',
                      style: TextStyle(
                        fontSize: 14,
                        color: isGateOpen ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isGateOpen ? Colors.green[700] : Colors.red[700],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  isGateOpen ? 'OPEN' : 'CLOSED',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            isGateOpen
                ? 'Gate hours: 10:00 AM - 11:00 PM\nNext closure in 3 hours 45 minutes'
                : 'Gate will reopen at 6:00 AM\nCurrent time: 11:30 PM',
            style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}
