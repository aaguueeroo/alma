import 'package:alma/core/engine/event_text_resolver.dart';
import 'package:alma/core/models/event_cast_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a pronoun has a capital only where a sentence starts', () {
    const EventCastMember leo = EventCastMember(
      name: 'Leo',
      role: 'friend',
      pronounSubject: 'he',
      pronounObject: 'him',
      pronounPossessive: 'his',
    );
    const Map<String, String> expected = {
      // A quoted sentence after a colon or a comma, whatever the quotes.
      'He says: "{x_subject} did."': 'He says: "He did."',
      "He says: '{x_subject} did.'": "He says: 'He did.'",
      'He says, ‘{x_subject} did.’': 'He says, ‘He did.’',
      // A quote in the middle of a sentence.
      'You call it "{x_possessive} problem".': 'You call it "his problem".',
      "You call it '{x_possessive} problem'.": "You call it 'his problem'.",
      // Everything else.
      '{x_subject} left.': 'He left.',
      '"I am fine." {x_subject} hung up.': '"I am fine." He hung up.',
      '"I am fine," {x_subject} said.': '"I am fine," he said.',
      'You wait... {x_subject} left. Why? {x_subject} knew.':
          'You wait... He left. Why? He knew.',
      'It ended. "{x_subject} did."': 'It ended. "He did."',
      'You see {x_object}, and {x_subject} ran.': 'You see him, and he ran.',
    };
    expected.forEach((String text, String result) {
      expect(EventTextResolver.resolve(text, {'x': leo}), result);
    });
  });
}
