class User {
  final String id;
  final String name;
  final String avatar;

  User({
    required this.id,
    required this.name,
    required this.avatar,
  });
}

class Comment {
  final String id;
  final User user;
  final String content;
  final String? replyTo;

  Comment({
    required this.id,
    required this.user,
    required this.content,
    this.replyTo,
  });
}

class Moment {
  final String id;
  final User user;
  final String content;
  final List<String> images;
  final String time;
  final List<String> likes;
  final List<Comment> comments;

  Moment({
    required this.id,
    required this.user,
    required this.content,
    required this.images,
    required this.time,
    required this.likes,
    required this.comments,
  });
}

final User user1 = User(
  id: '1',
  name: '小明',
  avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=xiaoming',
);

final User user2 = User(
  id: '2',
  name: '小红',
  avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=xiaohong',
);

final User user3 = User(
  id: '3',
  name: '小刚',
  avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=xiaogang',
);

final User user4 = User(
  id: '4',
  name: '小美',
  avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=xiaomei',
);

final User user5 = User(
  id: '5',
  name: '大壮',
  avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=dazhuang',
);

List<Moment> createMockMoments(List<String> bingImages) {
  final List<String> images = bingImages.isNotEmpty ? bingImages : [
    'https://picsum.photos/seed/fallback1/400/600',
    'https://picsum.photos/seed/fallback2/400/500',
    'https://picsum.photos/seed/fallback3/400/400',
    'https://picsum.photos/seed/fallback4/400/700',
    'https://picsum.photos/seed/fallback5/400/450',
    'https://picsum.photos/seed/fallback6/400/300',
    'https://picsum.photos/seed/fallback7/400/350',
    'https://picsum.photos/seed/fallback8/400/450',
    'https://picsum.photos/seed/fallback9/400/500',
    'https://picsum.photos/seed/fallback10/400/800',
  ];

  int imageIndex = 0;
  String getNextImage() {
    if (imageIndex >= images.length) {
      imageIndex = 0;
    }
    return images[imageIndex++];
  }

  return [
    Moment(
      id: '1',
      user: user1,
      content: '今天天气真好，出去走走！🌞',
      images: [getNextImage(), getNextImage(), getNextImage()],
      time: '2024-01-15 10:30',
      likes: ['2', '3'],
      comments: [
        Comment(id: 'c1', user: user2, content: '确实不错，一起啊！'),
        Comment(id: 'c2', user: user1, content: '好呀！', replyTo: 'c1'),
      ],
    ),
    Moment(
      id: '2',
      user: user2,
      content: '周末去了一趟海边，风景太美了！🌊',
      images: [getNextImage(), getNextImage()],
      time: '2024-01-14 18:20',
      likes: ['1', '3', '4'],
      comments: [
        Comment(id: 'c3', user: user3, content: '好想去啊！'),
      ],
    ),
    Moment(
      id: '3',
      user: user3,
      content: '终于完成了一个大项目，给自己放个假！🎉',
      images: [],
      time: '2024-01-14 15:00',
      likes: ['1', '2', '4', '5'],
      comments: [
        Comment(id: 'c4', user: user4, content: '恭喜恭喜！'),
        Comment(id: 'c5', user: user5, content: '太棒了！'),
      ],
    ),
    Moment(
      id: '4',
      user: user4,
      content: '今天做了一顿大餐，味道还不错！🍳',
      images: [getNextImage(), getNextImage(), getNextImage(), getNextImage()],
      time: '2024-01-13 20:15',
      likes: ['1', '2'],
      comments: [],
    ),
    Moment(
      id: '5',
      user: user5,
      content: '新入手的相机，试拍几张！📷',
      images: [getNextImage()],
      time: '2024-01-13 12:30',
      likes: ['1', '3', '4'],
      comments: [
        Comment(id: 'c6', user: user1, content: '拍得真不错！'),
        Comment(id: 'c7', user: user3, content: '什么型号？'),
        Comment(id: 'c8', user: user5, content: '索尼A7M4', replyTo: 'c7'),
      ],
    ),
    Moment(
      id: '6',
      user: user1,
      content: '读书笔记：《人类简史》真的很有意思，推荐大家看看！📚',
      images: [getNextImage(), getNextImage()],
      time: '2024-01-12 22:00',
      likes: ['2', '4'],
      comments: [
        Comment(id: 'c9', user: user2, content: '正在看！'),
      ],
    ),
    Moment(
      id: '7',
      user: user2,
      content: '健身房打卡第30天！💪',
      images: [getNextImage()],
      time: '2024-01-12 19:30',
      likes: ['1', '3', '5'],
      comments: [],
    ),
    Moment(
      id: '8',
      user: user3,
      content: '下雪了！❄️ 好久没见过这么大的雪了',
      images: [getNextImage(), getNextImage(), getNextImage(), getNextImage(), getNextImage(), getNextImage()],
      time: '2024-01-11 09:00',
      likes: ['1', '2', '4', '5'],
      comments: [
        Comment(id: 'c10', user: user4, content: '好美！'),
        Comment(id: 'c11', user: user5, content: '羡慕北方的雪'),
      ],
    ),
    Moment(
      id: '9',
      user: user4,
      content: '今天参加了一个技术分享会，收获满满！💻',
      images: [],
      time: '2024-01-11 15:30',
      likes: ['1', '3'],
      comments: [
        Comment(id: 'c12', user: user1, content: '讲了什么内容？'),
      ],
    ),
    Moment(
      id: '10',
      user: user5,
      content: '自驾游去了一趟西藏，沿途风景太震撼了！🏔️',
      images: [getNextImage(), getNextImage(), getNextImage()],
      time: '2024-01-10 20:00',
      likes: ['1', '2', '3', '4'],
      comments: [
        Comment(id: 'c13', user: user1, content: '一直想去！'),
        Comment(id: 'c14', user: user2, content: '路况怎么样？'),
      ],
    ),
  ];
}