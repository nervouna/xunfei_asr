import 'dart:convert';

import 'package:crypto/crypto.dart';

/// 讯飞 LFASR SDK 签名生成模块
class Signer {
  /// 生成签名
  ///
  /// 按照公式 base64(HmacSHA1(MD5(appId + ts), secretKey)) 生成 signa 字符串。
  ///
  /// [appId] 应用 ID
  /// [secretKey] 密钥
  /// [ts] 时间戳（秒）
  static String generateSigna({
    required String appId,
    required String secretKey,
    required String ts,
  }) {
    // 1. 拼接 appId + ts，计算 MD5，得到 32 位小写十六进制字符串
    final baseString = utf8.encode(appId + ts);
    final md5Hex = md5.convert(baseString).toString();

    // 2. 以 secretKey 为密钥，对 MD5 十六进制字符串做 HmacSHA1
    final hmacSha1 = Hmac(sha1, utf8.encode(secretKey));
    final hmacDigest = hmacSha1.convert(utf8.encode(md5Hex));

    // 3. Base64 编码 HmacSHA1 结果
    return base64.encode(hmacDigest.bytes);
  }
}
