import 'dart:io';

import 'package:home_info_point_client/home_info_point_client.dart';
import 'package:test/test.dart';

void main() {
  test('reports when the root rule does not match the HTML', () async {
    final config = await File('lib/assets/hip_config_default.json')
        .readAsString();
    final interpreter = HipInterpreter.fromJsonString(config);

    expect(
      () => interpreter.interpret('<html><body></body></html>'),
      throwsA(isA<FormatException>()),
    );
  });

  test('interprets nested rules from the default config', () async {
    final config = await File('lib/assets/hip_config_default.json')
        .readAsString();
    final interpreter = HipInterpreter.fromJsonString(config);
    const html = '''
      <div class="pupilinfo">
        <h3><a>PBSk</a> - Politische Bildung/Sozialkunde</h3>
        <table class="t02"><tbody>
          <tr><th>Datum</th><th>Zensur</th><th>Bemerkung</th><th>Teilnote</th><th>Hj.</th></tr>
          <tr><td>18.09.2026</td><td>14</td><td>Projekt</td><td>Einfach</td><td>1.</td></tr>
        </tbody></table>
        <h3>Fehltage</h3>
        <table class="t02"><tbody>
          <tr><th>Datum</th><th>Entschuldigt</th><th>Hj.</th></tr>
        </tbody></table>
        <h3>Fehlstunden</h3>
        <table class="t02"><tbody>
          <tr><th>Datum</th><th>Fach</th><th>Stunden / Minuten</th><th>Entschuldigt</th><th>Hj.</th></tr>
          <tr><td>07.09.2026</td><td>Mathematik</td><td>2 Std.</td><td>Entschuldigt</td><td>1.</td></tr>
        </tbody></table>
        <table class="t02"><tbody>
          <tr><th>Datum</th><th>Fach</th><th>Hausaufgaben</th></tr>
          <tr><td>18.11.2026</td><td>Latein</td><td>Vokabeln lernen<br></td></tr>
        </tbody></table>
      </div>
    ''';

    final result = interpreter.interpret(html) as Map<String, dynamic>;
    final subjects = result['subjects'] as List<dynamic>;
    final subject = subjects.single as Map<String, dynamic>;
    final grades = subject['grades'] as List<dynamic>;
    final grade = grades.single as Map<String, dynamic>;
    final absenceDays = result['absenceDays'] as List<dynamic>;
    final absenceDayEntries =
        (absenceDays.single as Map<String, dynamic>)['entries']
            as List<dynamic>;
    final absenceLessons = result['absenceLessons'] as List<dynamic>;
    final absenceLessonEntries =
        (absenceLessons.single as Map<String, dynamic>)['entries']
            as List<dynamic>;
    final homework = result['homework'] as List<dynamic>;
    final homeworkEntries =
        (homework.single as Map<String, dynamic>)['entries'] as List<dynamic>;
    final homeworkEntry = homeworkEntries.single as Map<String, dynamic>;

    expect(interpreter.rootRule.name, 'homeInfoPoint');
    expect(subject['abbreviation'], 'PBSk');
    expect(subject['title'], 'PBSk - Politische Bildung/Sozialkunde');
    expect(grade, {
      'date': '18.09.2026',
      'grade': '14',
      'comment': 'Projekt',
      'weighting': 'Einfach',
      'semester': '1.',
    });
    expect(absenceDayEntries, isEmpty);
    expect(absenceLessonEntries.single, {
      'date': '07.09.2026',
      'subject': 'Mathematik',
      'duration': '2 Std.',
      'excused': 'Entschuldigt',
      'semester': '1.',
    });
    expect(homeworkEntry, {
      'date': '18.11.2026',
      'subject': 'Latein',
      'description': 'Vokabeln lernen',
    });
  });
}
