import 'package:flutter/material.dart';
import '../data/moment_data.dart';
import '../services/device_performance_service.dart';
import 'cache_image_provider.dart';
import 'image_preview_page.dart';

class MomentCard extends StatefulWidget {
  final Moment moment;

  const MomentCard({super.key, required this.moment});

  @override
  State<MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends State<MomentCard> {
  late List<String> _likes;
  late List<Comment> _comments;
  bool _isLiked = false;
  String _commentText = '';
  bool _showCommentInput = false;
  late DevicePerformanceService _performanceService;

  @override
  void initState() {
    super.initState();
    _performanceService = DevicePerformanceService();
    _likes = List.from(widget.moment.likes);
    _comments = List.from(widget.moment.comments);
    _isLiked = _likes.contains('current_user');
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _likes.remove('current_user');
        _isLiked = false;
      } else {
        _likes.add('current_user');
        _isLiked = true;
      }
    });
  }

  void _addComment() {
    if (_commentText.trim().isEmpty) return;

    final newComment = Comment(
      id: 'c${DateTime.now().millisecondsSinceEpoch}',
      user: User(
        id: 'current_user',
        name: '我',
        avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=me',
      ),
      content: _commentText.trim(),
    );

    setState(() {
      _comments.add(newComment);
      _commentText = '';
      _showCommentInput = false;
    });
  }

  void _onImageTap(int index) {
    if (!_performanceService.shouldUseComplexAnimations()) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImagePreviewPage(
          images: widget.moment.images,
          initialIndex: index,
        ),
      ),
    );
  }

  Widget _buildImageWidget(String imageUrl, int index) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: GestureDetector(
        onTap: () => _onImageTap(index),
        child: Image(
          image: CacheImageProvider(imageUrl),
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }
            return Container(
              color: Colors.grey[100],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[100],
              child: const Icon(
                Icons.broken_image,
                color: Colors.grey,
                size: 32,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    if (widget.moment.images.isEmpty) return const SizedBox.shrink();

    if (widget.moment.images.length == 1) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: _buildImageWidget(widget.moment.images[0], 0),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: widget.moment.images.length,
        itemBuilder: (context, index) {
          return _buildImageWidget(widget.moment.images[index], index);
        },
      ),
    );
  }

  Widget _buildLikesSection() {
    if (_likes.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.favorite,
            size: 14,
            color: Colors.red,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              _likes.length == 1 ? '1人点赞' : '${_likes.length}人点赞',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection() {
    if (_comments.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _comments.map((comment) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12, color: Colors.black87),
                children: [
                  TextSpan(
                    text: comment.user.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  if (comment.replyTo != null)
                    const TextSpan(
                      text: ' 回复 ',
                      style: TextStyle(color: Colors.grey),
                    ),
                  if (comment.replyTo != null)
                    TextSpan(
                      text: _getReplyUserName(comment.replyTo!),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  TextSpan(text: '：${comment.content}'),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getReplyUserName(String commentId) {
    final replyComment = _comments.firstWhere(
      (c) => c.id == commentId,
      orElse: () => Comment(id: '', user: User(id: '', name: '', avatar: ''), content: ''),
    );
    return replyComment.user.name;
  }

  @override
  Widget build(BuildContext context) {
    final useShadows = _performanceService.shouldUseShadows();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: useShadows
            ? [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: Image(
                  image: CacheImageProvider(widget.moment.user.avatar),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey[200],
                      child: const Icon(Icons.person, size: 20, color: Colors.grey),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.moment.user.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      widget.moment.time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.more_horiz,
                size: 20,
                color: Colors.grey,
              ),
            ],
          ),
          if (widget.moment.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.moment.content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ),
          _buildImageGrid(),
          _buildLikesSection(),
          _buildCommentsSection(),
          Container(
            height: 0.5,
            color: Colors.grey[200],
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton(
                onPressed: _toggleLike,
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite,
                      size: 18,
                      color: _isLiked ? Colors.red : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '赞',
                      style: TextStyle(
                        fontSize: 14,
                        color: _isLiked ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _showCommentInput = !_showCommentInput;
                  });
                },
                child: Row(
                  children: const [
                    Icon(
                      Icons.message,
                      size: 18,
                      color: Colors.grey,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '评论',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showCommentInput)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: _commentText),
                      onChanged: (value) {
                        setState(() {
                          _commentText = value;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: '输入评论...',
                        hintStyle: TextStyle(fontSize: 13),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _addComment,
                    child: const Text(
                      '发送',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}