class BookModel {
  final String title;
  final String author;
  final String coverImage;
  final int minutes;
  final String summaryLength;

  BookModel({
    required this.title,
    this.author = '',
    this.coverImage = '',
    this.minutes = 10,
    this.summaryLength = 'detailed',
  });

  BookModel copyWith({
    String? title,
    String? author,
    String? coverImage,
    int? minutes,
    String? summaryLength,
  }) {
    return BookModel(
      title: title ?? this.title,
      author: author ?? this.author,
      coverImage: coverImage ?? this.coverImage,
      minutes: minutes ?? this.minutes,
      summaryLength: summaryLength ?? this.summaryLength,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'author': author,
        'coverImage': coverImage,
        'minutes': minutes,
        'summaryLength': summaryLength,
      };

  factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
        title: json['title'] ?? '',
        author: json['author'] ?? '',
        coverImage: json['coverImage'] ?? '',
        minutes: json['minutes'] ?? 10,
        summaryLength: json['summaryLength'] ?? 'detailed',
      );
}
