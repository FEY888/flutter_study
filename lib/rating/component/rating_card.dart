import 'dart:math';

import 'package:actual/common/const/colors.dart';
import 'package:flutter/material.dart';
// 이거 import하면 mapIndexed를 할수있어서 map 에서 index를 받을 수 있다.
import 'package:collection/collection.dart';

import '../model/rating_model.dart';

class RatingCard extends StatelessWidget {
  //NetworkImage
  //AssetImage
  //CircleAvatar
  final ImageProvider avatarImage;
  // 리스트로 위젯 이미지를 보여줄 때
  final List<Image> images;
  // 별점
  final int rating;
  // 이메일
  final String email;
  // 리뷰 내용
  final String content;

  const RatingCard({
    required this.avatarImage,
    required this.images,
    required this.rating,
    required this.email,
    required this.content,
    super.key,
  });

factory RatingCard.fromModel({
    required RatingModel model,
}) {
  return RatingCard(
      avatarImage: NetworkImage(
        model.user.imageUrl,
      ),
      images: model.imgUrls.map((e) =>
      Image.network(e)).toList(),
      rating: model.rating,
      email: model.user.username,
      content: model.content,
  );
}

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Header(
            avatarImage: avatarImage,
            email: email,
            rating: rating),
        const SizedBox(height: 8.0),
        _Body(content: content),
        if(images.length > 0)
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: SizedBox(
            height: 100,
            child: _Images(
              images: images,
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final ImageProvider avatarImage;
  final String email;
  final int rating;

  const _Header({
    required this.avatarImage,
    required this.email,
    required this.rating,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 12.0, backgroundImage: avatarImage),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            email,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        //별점
        ...List.generate(
          5,
          (index) => Icon(
            index < rating ? Icons.star : Icons.star_border_outlined,
            color: PRIMARY_COLOR,
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  final String content;
  const _Body({required this.content, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          // Flexible로해야 막 글이 길어지면 자동으로 아래 줄로 내려가게 됨.
          child: Text(
            content,
            style: TextStyle(color: BODY_TEXT_COLOR, fontSize: 14.0),
          ),
        ),
      ],
    );
  }
}

class _Images extends StatelessWidget {
  final List<Image> images;
  const _Images({required this.images, super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal, // 좌우로 스크롤하게 만듦
      children: images
          .mapIndexed(
            (index, e) => Padding(
              padding: EdgeInsets.only(
                right: index == images.length - 1 ? 0 : 16.0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(8.0),
                child: e,
              ),
            ),
          )
          .toList(),
    );
  }
}
