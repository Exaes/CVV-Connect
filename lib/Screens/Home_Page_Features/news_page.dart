import 'package:flutter/material.dart';

class NewsPage extends StatefulWidget {
  @override
  _NewsPageState createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> with TickerProviderStateMixin {
  String selectedCategory = 'All';
  late AnimationController _animationController;
  late AnimationController _refreshController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _refreshController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> newsArticles = [
    {
      'title': 'College Ranks #1 in National Engineering Survey 2025',
      'content': 'Our institution has been recognized as the top engineering college in the country for innovation, research excellence, and student outcomes.',
      'category': 'Achievement',
      'author': 'Dr. Sarah Johnson',
      'date': 'March 8, 2025',
      'readTime': '3 min read',
      'image': 'assets/news1.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.blue[700]!, Colors.blue[600]!],
      'icon': Icons.emoji_events,
      'likes': 245,
      'comments': 67,
    },
    {
      'title': 'New AI Research Lab Opens with ₹50 Crore Investment',
      'content': 'State-of-the-art artificial intelligence research facility inaugurated with cutting-edge equipment and partnerships with leading tech companies.',
      'category': 'Research',
      'author': 'Prof. Michael Chen',
      'date': 'March 6, 2025',
      'readTime': '5 min read',
      'image': 'assets/news2.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.indigo[600]!, Colors.indigo[500]!],
      'icon': Icons.biotech,
      'likes': 189,
      'comments': 43,
    },
    {
      'title': 'Students Win International Robotics Championship',
      'content': 'Team Phoenix from our robotics club secured first place in the Global Robotics Challenge, competing against 150+ universities worldwide.',
      'category': 'Student Life',
      'author': 'Jessica Miller',
      'date': 'March 4, 2025',
      'readTime': '4 min read',
      'image': 'assets/news3.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.blueGrey[600]!, Colors.blueGrey[500]!],
      'icon': Icons.smart_toy,
      'likes': 312,
      'comments': 89,
    },
    {
      'title': 'Green Campus Initiative: 100% Renewable Energy Achieved',
      'content': 'Our college becomes the first in the state to achieve complete energy independence through solar panels and wind turbines.',
      'category': 'Campus',
      'author': 'Environmental Committee',
      'date': 'March 2, 2025',
      'readTime': '6 min read',
      'image': 'assets/news4.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.teal[600]!, Colors.teal[500]!],
      'icon': Icons.eco,
      'likes': 156,
      'comments': 34,
    },
    {
      'title': 'New Industry Partnership Program Launched',
      'content': 'Partnership with 25+ leading companies to provide internships, projects, and direct placement opportunities for final year students.',
      'category': 'Career',
      'author': 'Placement Cell',
      'date': 'February 28, 2025',
      'readTime': '4 min read',
      'image': 'assets/news5.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.deepPurple[600]!, Colors.deepPurple[500]!],
      'icon': Icons.business_center,
      'likes': 278,
      'comments': 52,
    },
    {
      'title': 'Annual Cultural Fest "Technomania 2025" Dates Announced',
      'content': 'Three-day extravaganza featuring competitions, performances, guest lectures, and exhibitions. Registration opens next week.',
      'category': 'Events',
      'author': 'Cultural Committee',
      'date': 'February 26, 2025',
      'readTime': '3 min read',
      'image': 'assets/news6.jpg',
      'isBreaking': false,
      'gradientColors': [Colors.lightBlue[600]!, Colors.lightBlue[500]!],
      'icon': Icons.celebration,
      'likes': 445,
      'comments': 123,
    },
  ];

  List<String> get categories => ['All', 'Achievement', 'Research', 'Student Life', 'Campus', 'Career', 'Events'];

  List<Map<String, dynamic>> getFilteredNews() {
    if (selectedCategory == 'All') return newsArticles;
    return newsArticles.where((article) => article['category'] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshController.forward();
          await Future.delayed(Duration(milliseconds: 1000));
          _refreshController.reset();
        },
        child: CustomScrollView(
          slivers: [
            // Enhanced Header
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
                        Colors.blue[700]!,
                        Colors.indigo[600]!,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background decorative elements
                      Positioned(
                        top: -30,
                        right: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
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
                            children: [
                              // News icon with title
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.25),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      Icons.newspaper,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'College News',
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w900,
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
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Stay updated with campus happenings',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white.withOpacity(0.95),
                                            fontWeight: FontWeight.w500,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black.withOpacity(0.2),
                                                offset: Offset(0, 1),
                                                blurRadius: 2,
                                              ),
                                            ],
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
            ),

            // Category Filter
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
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

            // News Articles
            SliverPadding(
              padding: EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(
                              (index * 0.1).clamp(0.0, 1.0),
                              ((index * 0.1) + 0.2).clamp(0.0, 1.0),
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
                                ((index * 0.1) + 0.2).clamp(0.0, 1.0),
                                curve: Curves.easeOut,
                              ),
                            )),
                            child: _buildNewsCard(getFilteredNews()[index], index),
                          ),
                        );
                      },
                    );
                  },
                  childCount: getFilteredNews().length,
                ),
              ),
            ),

            // Bottom padding
            SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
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
        selectedColor: Colors.blue[50],
        labelStyle: TextStyle(
          color: isSelected ? Colors.blue[700] : Colors.grey[600],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: BorderSide(
            color: isSelected ? Colors.blue[700]! : Colors.grey[300]!,
          ),
        ),
      ),
    );
  }

  Widget _buildNewsCard(Map<String, dynamic> article, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          // Navigate to full article
        },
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with icon, category and date
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.indigo[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      article['icon'],
                      color: Colors.indigo[700],
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.blue[200]!),
                                ),
                                child: Text(
                                  article['category'],
                                  style: TextStyle(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                article['date'],
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black54),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Title
              Text(
                article['title'],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: 6),
              
              // Content
              Text(
                article['content'],
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: 10),
              
              // Author and read time
              Row(
                children: [
                  Flexible(
                    flex: 2,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person, size: 12, color: Colors.grey[500]),
                        SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            article['author'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                        SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            article['readTime'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer(),
                  // Engagement stats
                  _buildEngagementButton(
                    Icons.favorite_border,
                    article['likes'].toString(),
                    Colors.grey[500]!,
                  ),
                  SizedBox(width: 8),
                  _buildEngagementButton(
                    Icons.comment_outlined,
                    article['comments'].toString(),
                    Colors.grey[500]!,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEngagementButton(IconData icon, String count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        SizedBox(width: 2),
        Text(
          count,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
