/// Model to represent media items (images and videos) in the gallery
class MediaItem {
  final String url;
  final MediaType type;
  final int index;

  MediaItem({
    required this.url,
    required this.type,
    required this.index,
  });
}

enum MediaType {
  image,
  video,
}

