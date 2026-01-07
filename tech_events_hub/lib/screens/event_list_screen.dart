import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
// Format ngày
import '../services/api_service.dart';
import '../models/event_model.dart';
import '../models/category_model.dart';
import 'registration_form.dart';

class EventListScreen extends StatefulWidget {
  @override
  _EventListScreenState createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final ApiService _apiService = ApiService();
  final ScrollController _scrollController = ScrollController();

  List<Event> _events = [];
  List<Category> _categories = [];

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;
  int? _selectedCategoryId; // Null nghĩa là chọn "Tất cả"

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchEvents();

    // Lắng nghe sự kiện cuộn để làm Infinite Scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreEvents();
      }
    });
  }

  // 1. Lấy danh mục
  void _fetchCategories() async {
    var cats = await _apiService.getCategories();
    setState(() {
      _categories = cats;
    });
  }

  // 2. Lấy sự kiện (Lần đầu hoặc khi đổi filter)
  void _fetchEvents({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _events.clear();
        _currentPage = 1;
        _totalPages = 1;
      });
    }

    try {
      var data = await _apiService.getEvents(
        page: _currentPage,
        categoryId: _selectedCategoryId,
      );
      setState(() {
        _events = data['events'];
        _totalPages = data['meta']['pageCount'];
      });
    } catch (e) {
      print("Lỗi load events: $e");
    }
  }

  // 3. Load thêm khi cuộn xuống đáy
  void _loadMoreEvents() async {
    if (_currentPage >= _totalPages || _isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    try {
      int nextPage = _currentPage + 1;
      var data = await _apiService.getEvents(
        page: nextPage,
        categoryId: _selectedCategoryId,
      );

      setState(() {
        _events.addAll(data['events']);
        _currentPage = nextPage;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- PHẦN BỘ LỌC (FILTER) ---
        Container(
          height: 60,
          padding: EdgeInsets.symmetric(vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 10),
            itemCount: _categories.length + 1, // +1 cho nút "Tất cả"
            itemBuilder: (context, index) {
              bool isAll = index == 0;
              Category? cat = isAll ? null : _categories[index - 1];
              bool isSelected = isAll
                  ? _selectedCategoryId == null
                  : _selectedCategoryId == cat!.id;

              return Padding(
                padding: EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(isAll ? "Tất cả" : cat!.name),
                  selected: isSelected,
                  selectedColor: Colors.blueAccent,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedCategoryId = isAll ? null : cat!.id;
                        _fetchEvents(refresh: true);
                      });
                    }
                  },
                ),
              );
            },
          ),
        ),

        // --- PHẦN DANH SÁCH SỰ KIỆN ---
        Expanded(
          child: _events.isEmpty
              ? Center(child: Text("Không có sự kiện nào"))
              : ListView.builder(
                  controller: _scrollController,
                  itemCount: _events.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _events.length) {
                      return Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final event = _events[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RegistrationForm(eventName: event.name),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Ảnh sự kiện
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                              child: event.imageUrl != null
                                  ? CachedNetworkImage(
                                      imageUrl: event.imageUrl!,
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        height: 150,
                                        color: Colors.grey[200],
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                            height: 150,
                                            color: Colors.grey,
                                            child: Icon(Icons.error),
                                          ),
                                    )
                                  : Container(
                                      height: 150,
                                      color: Colors.blue[100],
                                      child: Center(
                                        child: Icon(
                                          Icons.image,
                                          size: 50,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        event.date ?? "Chưa có ngày",
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    event.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
