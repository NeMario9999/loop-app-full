import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../../config/theme.dart';
import '../../../services/api/api_client.dart';
import '../../../services/websocket/chat_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiClient _apiClient = ApiClient();
  
  List<dynamic> _posts = [];
  List<dynamic> _myPosts = [];
  List<dynamic> _savedPosts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    await _loadPosts();
    await _loadMyPosts();
    await _loadSavedPosts();
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadPosts() async {
    try {
      final response = await _apiClient.dio.get('/posts');
      print('✅ Loaded ${response.data.length} posts');
      setState(() {
        _posts = response.data;
      });
    } on DioException catch (e) {
      print('❌ Error loading posts: ${e.message}');
      setState(() {
        _error = 'Ошибка загрузки: ${e.message}';
      });
    }
  }

  Future<void> _loadMyPosts() async {
    try {
      final currentUserId = ChatService.currentUserId ?? '1';
      setState(() {
        _myPosts = _posts.where((post) => 
          post['authorId']?.toString() == currentUserId
        ).toList();
      });
      print('✅ Loaded ${_myPosts.length} my posts');
    } catch (e) {
      print('Error loading my posts: $e');
      setState(() {
        _myPosts = [];
      });
    }
  }

  Future<void> _loadSavedPosts() async {
    try {
      setState(() {
        _savedPosts = [];
      });
    } catch (e) {
      print('Error loading saved posts: $e');
      setState(() {
        _savedPosts = [];
      });
    }
  }

  // МЕТОД УДАЛЕНИЯ ПОСТА
  Future<void> _deletePost(dynamic post) async {
    // Показываем диалог подтверждения
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить объявление?'),
        content: Text('Вы уверены, что хотите удалить "${post['description']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final postId = post['id'];
      await _apiClient.dio.delete('/posts/$postId');
      
      // Обновляем списки
      await _loadPosts();
      await _loadMyPosts();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Объявление удалено!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка удаления: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showCreatePostDialog() {
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новое объявление'),
        content: TextField(
          controller: descriptionController,
          decoration: const InputDecoration(
            labelText: 'Описание',
            hintText: 'Введите описание объявления',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _createPost(descriptionController.text);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Опубликовать'),
          ),
        ],
      ),
    );
  }

  Future<void> _createPost(String description) async {
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите описание')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUserId = ChatService.currentUserId ?? '1';
      final currentUserName = ChatService.currentUserName ?? 'Пользователь';
      
      await _apiClient.dio.post('/posts', data: {
        'description': description,
        'author': currentUserName,
        'authorId': currentUserId,
        'price': 0,
      });
      
      await _loadPosts();
      await _loadMyPosts();
      
      _tabController.animateTo(0);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Объявление создано!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showPostDetails(dynamic post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PostDetailsSheet(
        post: post,
        onContact: () {
          Navigator.pop(context);
          final sellerId = post['authorId']?.toString() ?? '2';
          final sellerName = post['author'] ?? 'Продавец';
          context.push('/chat/$sellerId', extra: {
            'sellerName': sellerName,
          });
        },
        onDelete: () => _deletePost(post),
        isOwner: post['authorId']?.toString() == ChatService.currentUserId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Объявления'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.textPrimary,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Все'),
            Tab(text: 'Избранное'),
            Tab(text: 'Мои'),
          ],
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/chats');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Чаты'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профиль'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAllData,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }
    
    return TabBarView(
      controller: _tabController,
      children: [
        _posts.isEmpty ? _buildEmptyState('Нет объявлений') : _buildGrid(_posts, false),
        _savedPosts.isEmpty ? _buildEmptyState('Нет сохранённых объявлений') : _buildGrid(_savedPosts, false),
        _myPosts.isEmpty ? _buildEmptyMyPosts() : _buildGrid(_myPosts, true),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _showCreatePostDialog,
            child: const Text('Создать объявление'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMyPosts() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_circle_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('У вас пока нет объявлений'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _showCreatePostDialog,
            child: const Text('Создать объявление'),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<dynamic> posts, bool showDeleteButton) {
    print('📱 Building grid with ${posts.length} posts');
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.7,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return GestureDetector(
          onTap: () => _showPostDetails(post),
          child: Stack(
            children: [
              _buildProductCard(post),
              if (showDeleteButton)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _deletePost(post),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductCard(dynamic post) {
    final title = post['description'] ?? 'Без описания';
    final price = post['price'] ?? 0;
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: const Center(
              child: Icon(Icons.image, size: 40, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (price > 0)
                  Text(
                    '$price сом',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.favorite_border, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${post['likes'] ?? 0}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Детальное окно объявления с кнопкой удаления
class _PostDetailsSheet extends StatelessWidget {
  final dynamic post;
  final VoidCallback onContact;
  final VoidCallback onDelete;
  final bool isOwner;

  const _PostDetailsSheet({
    required this.post,
    required this.onContact,
    required this.onDelete,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    final description = post['description'] ?? 'Нет описания';
    final price = post['price'] ?? 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Icon(Icons.image, size: 60, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (price > 0)
                        Text(
                          '$price сом',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 20,
                              child: Icon(Icons.person, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Продавец',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                Text(
                                  post['author'] ?? 'Пользователь',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.favorite_border, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Text('${post['likes'] ?? 0}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: onContact,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                        ),
                        child: const Text('Написать продавцу'),
                      ),
                    ),
                  ],
                ),
              ),
              if (isOwner)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onDelete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Удалить объявление'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}