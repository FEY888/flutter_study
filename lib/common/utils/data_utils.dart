import 'dart:convert';
import 'dart:math';

import '../const/data.dart';

class DataUtils {
  ///무조건 static 이여야한다.
  static String pathToUrl(String value) {
    return 'http://$ip$value';
  }


  static List<String> listpathsToUrls(List paths) {
    return paths.map((e) => pathToUrl(e)).toList();
  }

  static String plainToBase64(String plain) {

    /// Base64로 인코딩 하는법! - 외우기
    Codec<String, String> stringToBase64 = utf8.fuse(base64);

    String encoded = stringToBase64.encode(plain);

    return encoded;
  }
}
