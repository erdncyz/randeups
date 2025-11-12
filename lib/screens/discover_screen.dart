import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_button.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String _searchQuery = '';
  List<String> _followingUsers = [];

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _authService.getAllUsers();
      final currentUser = await _authService.getCurrentUserProfile();

      setState(() {
        _users = users;
        _followingUsers = currentUser.following;
        _isLoading = false;
      });
    } catch (e) {
      print('Kullanıcılar yüklenirken hata: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kullanıcılar yüklenemedi: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  Future<void> _toggleFollow(UserModel user) async {
    try {
      if (_followingUsers.contains(user.id)) {
        await _authService.unfollowUser(user.id);
        setState(() {
          _followingUsers.remove(user.id);
        });
      } else {
        await _authService.followUser(user.id);
        setState(() {
          _followingUsers.add(user.id);
        });
      }
    } catch (e) {
      print('Follow/Unfollow error: $e');
      // Only show error message if operation failed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  List<UserModel> get _filteredUsers {
    // Filter out current user
    final currentUserId = _authService.currentUser?.uid;
    var filteredList =
        _users.where((user) => user.id != currentUserId).toList();

    // Apply search filter if query is not empty
    if (_searchQuery.isNotEmpty) {
      filteredList = filteredList.where((user) {
        return user.displayName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (user.bio?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false) ||
            user.interests.any((interest) =>
                interest.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }

    return filteredList;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              const Color(0xFF667eea),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    Colors.white.withOpacity(0.1),
                                    Colors.white.withOpacity(0.05)
                                  ]
                                : [
                                    Colors.grey.withOpacity(0.1),
                                    Colors.grey.withOpacity(0.05)
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black.withOpacity(0.1)
                                  : Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: isDark ? Colors.white : Colors.black,
                            size: 20,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          Text(
                            'Kullanıcıları Keşfet',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            '${_filteredUsers.length} kullanıcı bulundu',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        width: 40,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Search Bar
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                              Colors.white.withOpacity(0.08),
                              Colors.white.withOpacity(0.03)
                            ]
                          : [
                              Colors.grey.withOpacity(0.08),
                              Colors.grey.withOpacity(0.03)
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withOpacity(0.1)
                            : Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF667eea).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.search,
                          color: const Color(0xFF667eea),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'İsim, bio veya ilgi alanı ara...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white60 : Colors.black45,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.clear,
                              color: isDark ? Colors.white70 : Colors.black54,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Users List
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _searchQuery.isEmpty
                                    ? Icons.people_outline
                                    : Icons.search_off,
                                size: 64,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isEmpty
                                    ? 'Henüz kullanıcı bulunamadı'
                                    : 'Arama sonucu bulunamadı',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  color:
                                      isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            final isFollowing =
                                _followingUsers.contains(user.id);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    print(
                                        'Navigating to profile with ID: ${user.id}, Name: ${user.displayName}');
                                    Navigator.pushNamed(
                                      context,
                                      '/profile',
                                      arguments: user.id,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isDark
                                            ? [
                                                Colors.white.withOpacity(0.08),
                                                Colors.white.withOpacity(0.03)
                                              ]
                                            : [Colors.white, Colors.white],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.white.withOpacity(0.15)
                                            : Colors.grey.withOpacity(0.2),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isDark
                                              ? Colors.black.withOpacity(0.15)
                                              : Colors.black.withOpacity(0.08),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                        BoxShadow(
                                          color: isDark
                                              ? Colors.white.withOpacity(0.05)
                                              : Colors.white.withOpacity(0.8),
                                          blurRadius: 1,
                                          offset: const Offset(0, -1),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        // Profile Photo
                                        Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [
                                                const Color(0xFF667eea),
                                                const Color(0xFF764ba2)
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF667eea)
                                                    .withOpacity(0.3),
                                                blurRadius: 12,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: Container(
                                            margin: const EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isDark
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                            child: ClipOval(
                                              child: user.photoURL != null &&
                                                      user.photoURL!.isNotEmpty
                                                  ? CachedNetworkImage(
                                                      imageUrl: user.photoURL!,
                                                      fit: BoxFit.cover,
                                                      placeholder:
                                                          (context, url) =>
                                                              Container(
                                                        color: Colors.grey
                                                            .withOpacity(0.3),
                                                        child: Icon(
                                                          Icons.person,
                                                          size: 35,
                                                          color: isDark
                                                              ? Colors.white
                                                              : Colors
                                                                  .grey[700],
                                                        ),
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          Icon(
                                                        Icons.person,
                                                        size: 35,
                                                        color: isDark
                                                            ? Colors.white
                                                            : Colors.grey[700],
                                                      ),
                                                    )
                                                  : Icon(
                                                      Icons.person,
                                                      size: 35,
                                                      color: isDark
                                                          ? Colors.white
                                                          : Colors.grey[700],
                                                    ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 16),

                                        // User Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      user.displayName,
                                                      style:
                                                          GoogleFonts.poppins(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isDark
                                                            ? Colors.white
                                                            : Colors.black,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (user.emailVerified)
                                                    Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              left: 4),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              2),
                                                      decoration: BoxDecoration(
                                                        color: Colors.green,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Icon(
                                                        Icons.verified,
                                                        color: Colors.white,
                                                        size: 12,
                                                      ),
                                                    ),
                                                ],
                                              ),

                                              const SizedBox(height: 4),

                                              if (user.bio != null &&
                                                  user.bio!.isNotEmpty)
                                                Text(
                                                  user.bio!,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    color: isDark
                                                        ? Colors.white70
                                                        : Colors.black54,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),

                                              const SizedBox(height: 8),

                                              // Interests
                                              if (user.interests.isNotEmpty)
                                                Wrap(
                                                  spacing: 4,
                                                  runSpacing: 4,
                                                  children: user.interests
                                                      .take(3)
                                                      .map((interest) {
                                                    return Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                                0xFF667eea)
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: Text(
                                                        interest,
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 10,
                                                          color: const Color(
                                                              0xFF667eea),
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(width: 16),

                                        // Follow Button
                                        Container(
                                          width: 80,
                                          height: 40,
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () => _toggleFollow(user),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient: isFollowing
                                                      ? null
                                                      : LinearGradient(
                                                          colors: [
                                                            const Color(
                                                                0xFF667eea),
                                                            const Color(
                                                                0xFF764ba2),
                                                          ],
                                                          begin:
                                                              Alignment.topLeft,
                                                          end: Alignment
                                                              .bottomRight,
                                                        ),
                                                  color: isFollowing
                                                      ? (isDark
                                                          ? Colors.white
                                                              .withOpacity(0.1)
                                                          : Colors.grey
                                                              .withOpacity(0.2))
                                                      : null,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: isFollowing
                                                      ? Border.all(
                                                          color: isDark
                                                              ? Colors.white
                                                                  .withOpacity(
                                                                      0.2)
                                                              : Colors.grey
                                                                  .withOpacity(
                                                                      0.3),
                                                          width: 1,
                                                        )
                                                      : null,
                                                  boxShadow: isFollowing
                                                      ? null
                                                      : [
                                                          BoxShadow(
                                                            color: const Color(
                                                                    0xFF667eea)
                                                                .withOpacity(
                                                                    0.3),
                                                            blurRadius: 8,
                                                            offset:
                                                                const Offset(
                                                                    0, 4),
                                                          ),
                                                        ],
                                                ),
                                                child: Center(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        isFollowing
                                                            ? Icons.check
                                                            : Icons.person_add,
                                                        size: 16,
                                                        color: isFollowing
                                                            ? (isDark
                                                                ? Colors.white
                                                                : Colors
                                                                    .black54)
                                                            : Colors.white,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        isFollowing
                                                            ? 'Takip'
                                                            : 'Takip',
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: isFollowing
                                                              ? (isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .black54)
                                                              : Colors.white,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
