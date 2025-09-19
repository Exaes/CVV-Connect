import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import 'Home_Page_Features/events_page.dart';
import 'Home_Page_Features/news_page.dart' as PlaceholderNews;
import 'Home_Page_Features/map_page.dart';
import 'Home_Page_Features/library_features.dart';
import 'Home_Page_Features/widgets/profile_menu.dart';
import 'Home_Page_Features/widgets/welcome_card.dart';
import 'Home_Page_Features/widgets/stats_grid.dart';
import 'Home_Page_Features/widgets/gate_access_card.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  PageController _pageController = PageController();

  List<Widget> get _pages => [
    CombinedHomePage(
      onEventsPressed: navigateToEvents,
      onNewsPressed: navigateToNews,
      onMapPressed: navigateToMap,
    ),
    EventsPage(),
    PlaceholderNews.NewsPage(),
    MapPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.school, color: Colors.blue[700], size: 20),
            ),
            SizedBox(width: 12),
            Text(
              'CVV Connect',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: Colors.black87),
            onPressed: () {
              // TODO: Add notifications functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notifications coming soon!')),
              );
            },
          ),
          ProfileMenu(),
          SizedBox(width: 12),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          _pageController.animateToPage(
            index,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.white,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article_outlined),
            activeIcon: Icon(Icons.article),
            label: 'News',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
        ],
      ),
    );
  }

  // Navigation methods for quick access
  void navigateToEvents() {
    setState(() {
      _selectedIndex = 1;
    });
    _pageController.animateToPage(
      1,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void navigateToNews() {
    setState(() {
      _selectedIndex = 2;
    });
    _pageController.animateToPage(
      2,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void navigateToMap() {
    setState(() {
      _selectedIndex = 3;
    });
    _pageController.animateToPage(
      3,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

class CombinedHomePage extends StatefulWidget {
  final VoidCallback? onEventsPressed;
  final VoidCallback? onNewsPressed;
  final VoidCallback? onMapPressed;

  const CombinedHomePage({
    Key? key,
    this.onEventsPressed,
    this.onNewsPressed,
    this.onMapPressed,
  }) : super(key: key);

  @override
  _CombinedHomePageState createState() => _CombinedHomePageState();
}

class _CombinedHomePageState extends State<CombinedHomePage> {
  // Boolean flag to control StatsGrid visibility
  // Set to true to HIDE the stats grid, false to SHOW it
  // Change this value when you want to enable/disable the stats grid feature
  bool _hideStatsGrid = true;

  // Academic Calendar Download Configuration
  static const String calendarUrl = 'https://example.com/academic-calendar-2024-25.pdf';
  static const String calendarFileName = 'Academic_Calendar_2024-25.pdf';

  Future<void> _refreshHome() async {
    // Simulate data refresh
    await Future.delayed(Duration(milliseconds: 1500));

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Home refreshed successfully!'),
        backgroundColor: Colors.green[600],
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showCalendarOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Academic Calendar'),
        content: Text('View calendar or download PDF file?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _downloadCalendar();
            },
            child: Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadCalendar() async {
    try {
      // Show loading dialog
      _showLoadingDialog();

      // Check and request storage permission
      if (Platform.isAndroid) {
        PermissionStatus permission = await Permission.storage.status;
        if (permission != PermissionStatus.granted) {
          permission = await Permission.storage.request();
          if (permission != PermissionStatus.granted) {
            Navigator.pop(context); // Close loading dialog
            _showErrorDialog('Storage permission is required to download files');
            return;
          }
        }
      }

      // Get the Downloads directory
      Directory? downloadsDirectory;
      if (Platform.isAndroid) {
        // Try to access the Downloads folder
        downloadsDirectory = Directory('/storage/emulated/0/Download');
        if (!await downloadsDirectory.exists()) {
          // Fallback to external storage directory
          downloadsDirectory = await getExternalStorageDirectory();
        }
      } else if (Platform.isIOS) {
        // For iOS, use documents directory
        downloadsDirectory = await getApplicationDocumentsDirectory();
      }

      if (downloadsDirectory == null) {
        Navigator.pop(context);
        _showErrorDialog('Could not access storage directory');
        return;
      }

      // Create the full file path
      final String filePath = p.join(downloadsDirectory.path, calendarFileName);

      // Download the file using Dio
      final dio = Dio();
      await dio.download(
        calendarUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            double progress = received / total;
            print('Download progress: ${(progress * 100).toInt()}%');
            // You could update a progress indicator here
          }
        },
      );

      Navigator.pop(context); // Close loading dialog

      // Show success dialog
      _showSuccessDialog(filePath);

    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      print('Download error: $e');
      _showErrorDialog('Download failed. Please check your internet connection and try again.');
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo[600]!),
              ),
              SizedBox(height: 16),
              Text(
                'Downloading Academic Calendar...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                'Please wait while we download the file',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSuccessDialog(String filePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[600], size: 24),
              SizedBox(width: 8),
              Text('Download Complete'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Academic Calendar has been successfully downloaded!'),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.folder, color: Colors.grey[600], size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Saved to: ${Platform.isAndroid ? 'Downloads' : 'Documents'} folder',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _openFileManager();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo[600],
              ),
              child: Text('Open Folder', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red[600], size: 24),
              SizedBox(width: 8),
              Text('Download Failed'),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _downloadCalendar(); // Retry download
              },
              child: Text('Retry'),
            ),
          ],
        );
      },
    );
  }

  void _openFileManager() {
    // This will open the file manager app on Android
    // For iOS, files are in the app's documents directory
    if (Platform.isAndroid) {
      // You could use intent to open file manager
      // For now, show a message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Check your Downloads folder in the file manager'),
          backgroundColor: Colors.green[600],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshHome,
      color: Colors.blue[700],
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            WelcomeCard(userName: 'Sreehari'),

            SizedBox(height: 24),

            // Gate Access Card
            GateAccessCard(),

            SizedBox(height: 24),

            // Stats Grid - conditionally shown based on _hideStatsGrid flag
            if (!_hideStatsGrid) ...[StatsGrid(), SizedBox(height: 32)],

            // Adjust spacing when stats grid is hidden
            if (_hideStatsGrid) SizedBox(height: 8),

            // Quick Access Section
            Text(
              'Quick Access',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),

            _buildQuickAccessCard(
              icon: Icons.event,
              title: 'Events',
              subtitle: 'Discover upcoming college events and activities',
              onTap: widget.onEventsPressed ?? () {},
            ),

            SizedBox(height: 16),

            _buildQuickAccessCard(
              icon: Icons.article,
              title: 'News',
              subtitle: 'Stay updated with latest college announcements',
              onTap: widget.onNewsPressed ?? () {},
            ),

            SizedBox(height: 16),

            _buildQuickAccessCard(
              icon: Icons.map,
              title: 'Campus Map',
              subtitle: 'Navigate our beautiful campus with ease',
              onTap: widget.onMapPressed ?? () {},
            ),

            SizedBox(height: 32),

            // Academic Section
            Text(
              'Academic Services',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),

            _buildAcademicCard(
              icon: Icons.schedule,
              title: 'Academic Calendar',
              subtitle: 'Important dates, events, and deadlines',
              onTap: () => _showCalendarOptions(context),
              trailing: IconButton(
                icon: Icon(Icons.download_outlined, color: Colors.blue[700]),
                onPressed: () => _downloadCalendar(),
              ),
            ),

            SizedBox(height: 16),

            _buildAcademicCard(
              icon: Icons.menu_book,
              title: 'Library access',
              subtitle: 'Timings and access information',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LibraryFeaturesPage(),
                  ),
                );
              },
              highlighted: true,
            ),

            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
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
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.indigo[700], size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademicCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool highlighted = false,
    Widget? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: highlighted
              ? Border.all(color: Colors.indigo[300]!, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: highlighted ? Colors.indigo[100] : Colors.indigo[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.indigo[700], size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
            if (highlighted)
              Container(
                margin: EdgeInsets.only(right: 8),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.indigo[700],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'NEW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (trailing != null)
              trailing
            else
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
