import 'package:flutter/material.dart';

class EventsPage extends StatefulWidget {
  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> with TickerProviderStateMixin {
  String selectedCategory = 'All';
  Set<String> registeredEvents = {};
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> events = [
    {
      'title': 'Tech Innovation Summit 2025',
      'description': 'Showcase cutting-edge technology, AI workshops, coding competitions, and startup pitch sessions',
      'date': 'March 15, 2025',
      'time': '9:00 AM - 6:00 PM',
      'venue': 'Main Auditorium & Labs',
      'attendees': '450',
      'maxAttendees': '500',
      'organizer': 'Computer Science Department',
      'category': 'Tech',
      'gradientColors': [Color(0xFF667eea), Color(0xFF764ba2)],
      'icon': Icons.computer,
      'isRegistered': false,
      'price': 'Free',
      'highlights': ['AI Workshop', 'Coding Contest', 'Tech Expo'],
    },
    {
      'title': 'Career Connect 2025',
      'description': 'Network with industry leaders, attend career talks, and explore internship opportunities with top companies',
      'date': 'March 20, 2025',
      'time': '10:00 AM - 4:00 PM',
      'venue': 'Sports Complex',
      'attendees': '320',
      'maxAttendees': '400',
      'organizer': 'Placement Cell',
      'category': 'Career',
      'gradientColors': [Color(0xFFf093fb), Color(0xFFf5576c)],
      'icon': Icons.work,
      'isRegistered': false,
      'price': 'Free',
      'highlights': ['Job Fair', 'Resume Review', 'Mock Interviews'],
    },
    {
      'title': 'Cultural Extravaganza',
      'description': 'A mesmerizing night of traditional and contemporary performances, food stalls, and cultural exhibitions',
      'date': 'March 25, 2025',
      'time': '6:00 PM - 11:00 PM',
      'venue': 'Open Air Theatre',
      'attendees': '280',
      'maxAttendees': '350',
      'organizer': 'Cultural Committee',
      'category': 'Cultural',
      'gradientColors': [Color(0xFF4facfe), Color(0xFF00f2fe)],
      'icon': Icons.theater_comedy,
      'isRegistered': false,
      'price': '₹100',
      'highlights': ['Live Music', 'Dance Shows', 'Food Festival'],
    },
    {
      'title': 'Inter-College Sports Championship',
      'description': 'Competitive sports tournament featuring football, basketball, cricket, and athletics across multiple days',
      'date': 'April 1-5, 2025',
      'time': '9:00 AM - 5:00 PM',
      'venue': 'Sports Complex',
      'attendees': '200',
      'maxAttendees': '300',
      'organizer': 'Sports Committee',
      'category': 'Sports',
      'gradientColors': [Color(0xFF43e97b), Color(0xFF38f9d7)],
      'icon': Icons.sports_soccer,
      'isRegistered': true,
      'price': '₹50',
      'highlights': ['Multiple Sports', '5-Day Event', 'Prize Money'],
    },
    {
      'title': 'Entrepreneurship Workshop',
      'description': 'Learn from successful entrepreneurs, develop business ideas, and compete in startup pitch competition',
      'date': 'March 30, 2025',
      'time': '2:00 PM - 8:00 PM',
      'venue': 'Seminar Hall',
      'attendees': '120',
      'maxAttendees': '150',
      'organizer': 'Business Club',
      'category': 'Business',
      'gradientColors': [Color(0xFFfa709a), Color(0xFFfee140)],
      'icon': Icons.lightbulb,
      'isRegistered': false,
      'price': '₹200',
      'highlights': ['Pitch Competition', 'Networking', 'Mentorship'],
    },
    {
      'title': 'Science & Research Symposium',
      'description': 'Present research papers, attend scientific talks, and explore latest innovations in science and technology',
      'date': 'April 10, 2025',
      'time': '9:00 AM - 5:00 PM',
      'venue': 'Science Block',
      'attendees': '180',
      'maxAttendees': '200',
      'organizer': 'Research Committee',
      'category': 'Academic',
      'gradientColors': [Color(0xFF8360c3), Color(0xFF2ebf91)],
      'icon': Icons.science,
      'isRegistered': false,
      'price': 'Free',
      'highlights': ['Research Papers', 'Lab Tours', 'Expert Talks'],
    },
  ];

  List<String> get categories => ['All', 'Tech', 'Career', 'Cultural', 'Sports', 'Business', 'Academic'];

  void registerForEvent(int index) {
    setState(() {
      events[index]['isRegistered'] = true;
      registeredEvents.add(events[index]['title']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully registered for ${events[index]['title']}!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<Map<String, dynamic>> getFilteredEvents() {
    if (selectedCategory == 'All') return events;
    return events.where((event) => event['category'] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // Enhanced App Bar
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF667eea),
                      Color(0xFF764ba2),
                      Color(0xFF8B5CF6),
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
                child: Stack(
                  children: [
                    // Background decorative elements
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      right: 30,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -30,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                    
                    // Main content
                    SafeArea(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20, 15, 20, 25),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Event icon with title
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.event_note,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    'College Events',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.3),
                                          offset: Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            // Subtitle with enhanced styling
                            Container(
                              padding: EdgeInsets.only(left: 44),
                              child: Flexible(
                                child: Text(
                                  'Discover amazing events happening around campus',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(0.95),
                                    fontWeight: FontWeight.w500,
                                    height: 1.3,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        offset: Offset(0, 1),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Category Filter Section
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Container(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return _buildCategoryChip(categories[index]);
                  },
                ),
              ),
            ),
          ),

          // Events Grid
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0, 0.5),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _animationController,
                          curve: Interval(
                            (index * 0.1).clamp(0.0, 1.0),
                            ((index * 0.1) + 0.3).clamp(0.0, 1.0),
                            curve: Curves.easeOutCubic,
                          ),
                        )),
                        child: FadeTransition(
                          opacity: Tween<double>(
                            begin: 0,
                            end: 1,
                          ).animate(CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(
                              (index * 0.1).clamp(0.0, 1.0),
                              ((index * 0.1) + 0.3).clamp(0.0, 1.0),
                              curve: Curves.easeOut,
                            ),
                          )),
                          child: _buildEventCard(getFilteredEvents()[index], index),
                        ),
                      );
                    },
                  );
                },
                childCount: getFilteredEvents().length,
              ),
            ),
          ),

          // Bottom padding
          SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    bool isSelected = selectedCategory == category;
    
    return Container(
      margin: EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(category),
        selected: isSelected,
        onSelected: (bool selected) {
          setState(() {
            selectedCategory = category;
          });
        },
        backgroundColor: Colors.white,
        selectedColor: Color(0xFF667eea).withOpacity(0.2),
        labelStyle: TextStyle(
          color: isSelected ? Color(0xFF667eea) : Colors.grey[600],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: isSelected ? Color(0xFF667eea) : Colors.grey[300]!,
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, int index) {
    bool isRegistered = event['isRegistered'];
    List<Color> gradientColors = event['gradientColors'];

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Card(
        elevation: 8,
        shadowColor: gradientColors[0].withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(minHeight: 300, maxHeight: 400),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: Stack(
            children: [
              // Background pattern
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              
              // Content
              Padding(
                padding: EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Header with icon and category
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            event['icon'],
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            event['category'],
                            style: TextStyle(
                              color: gradientColors[0],
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Title
                    Text(
                      event['title'],
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    
                    SizedBox(height: 6),
                    
                    // Description
                    Text(
                      event['description'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Event details
                    Row(
                      children: [
                        _buildEventDetail(Icons.calendar_today, event['date'], Colors.white),
                        SizedBox(width: 16),
                        _buildEventDetail(Icons.access_time, event['time'], Colors.white),
                      ],
                    ),
                    
                    SizedBox(height: 6),
                    
                    Row(
                      children: [
                        _buildEventDetail(Icons.location_on, event['venue'], Colors.white),
                        SizedBox(width: 16),
                        _buildEventDetail(Icons.people, '${event['attendees']}/${event['maxAttendees']}', Colors.white),
                      ],
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Highlights
                    Wrap(
                      spacing: 8,
                      children: event['highlights'].map<Widget>((highlight) {
                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            highlight,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Bottom row with price and action button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Entry Fee',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              event['price'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: isRegistered ? null : () => registerForEvent(index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isRegistered ? Colors.green : Colors.white,
                            foregroundColor: isRegistered ? Colors.white : gradientColors[0],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isRegistered ? Icons.check : Icons.add,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Text(
                                isRegistered ? 'Registered' : 'Register',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventDetail(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color.withOpacity(0.9)),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
