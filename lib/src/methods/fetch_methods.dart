import 'dart:io';

import 'package:home_info_point_client/src/hip_client.dart';
import 'package:home_info_point_client/src/models/hip_credentials.dart';

Future<HttpClientResponse> _fetchData(HipCredentials credentials) async {
  String cookieSessionId = "";

  HttpClient client = HttpClient();

  // get request on default page to receive session cookie
  HttpClientRequest clientRequest = await client.getUrl(
    Uri.https(HipClient.urlBase, '/${credentials.schoolCode}/default.php'),
  );
  HttpClientResponse clientResponse = await clientRequest.close();

  cookieSessionId = clientResponse.cookies
      .firstWhere((element) => element.name == "PHPSESSID")
      .value;

  // post request with credentials
  var uri = Uri.https(
    HipClient.urlBase,
    '/${credentials.schoolCode}/login.php',
  );

  HttpClientRequest clientRequest2 = await client.postUrl(uri);
  clientRequest2.cookies.add(Cookie("PHPSESSID", cookieSessionId));
  clientRequest2.headers.contentType = ContentType(
    "application",
    "x-www-form-urlencoded",
    charset: "utf-8",
  );
  clientRequest2.write(
    "username=${credentials.username}&password=${credentials.password}",
  );

  HttpClientResponse clientResponse2 = await clientRequest2.close();

  // catch errors
  String? postLocation = clientResponse2.headers.value(
    HttpHeaders.locationHeader,
  );

  if (postLocation == null || !postLocation.contains("getdata.php")) {
    client.close(force: true);
    print(clientResponse2.headers);
    throw Exception("Unable to verify credentials.");
  }

  // continue with get request and receive html

  HttpClientRequest clientRequest3 = await client.getUrl(
    uri.resolve(clientResponse2.headers.value(HttpHeaders.locationHeader)!),
  );
  clientRequest3.cookies.add(Cookie('PHPSESSID', cookieSessionId));

  final clientResponse3 = await clientRequest3.close();

  if (clientResponse3.statusCode != 200) {
    client.close(force: true);
    throw Exception("Final response code not `200.`");
  }

  return clientResponse3;
}

Future<bool> _verifyCredentials(HipCredentials credentials) async {
  String cookieSessionId = "";

  HttpClient client = HttpClient();

  // get request on default page to receive session cookie

  HttpClientRequest clientRequest = await client.getUrl(
    Uri.https(HipClient.urlBase, '/${credentials.schoolCode}/default.php'),
  );
  HttpClientResponse clientResponse = await clientRequest.close();

  cookieSessionId = clientResponse.cookies
      .firstWhere((element) => element.name == "PHPSESSID")
      .value;

  // post request with credentials
  var uri = Uri.https(
    HipClient.urlBase,
    '/${credentials.schoolCode}/login.php',
  );

  HttpClientRequest clientRequest2 = await client.postUrl(uri);
  clientRequest2.cookies.add(Cookie("PHPSESSID", cookieSessionId));
  clientRequest2.headers.contentType = ContentType(
    "application",
    "x-www-form-urlencoded",
    charset: "utf-8",
  );
  clientRequest2.write(
    "username=${credentials.username}&password=${credentials.password}",
  );

  HttpClientResponse clientResponse2 = await clientRequest2.close();

  // determine result
  String? postLocation = clientResponse2.headers.value(
    HttpHeaders.locationHeader,
  );

  if (postLocation?.contains("getdata.php") ?? false) {
    client.close(force: true);
    return true;
  }

  client.close(force: true);
  return false;
}
