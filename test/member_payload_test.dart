import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/screen/services/dto/member_dto.dart';

void main() {
  const member = CreateMemberDto.new;

  test('le payload ne contient que des champs acceptés par l\'API', () {
    final json = member(
      username: 'lina.fictive',
      password: 'motdepasse',
      firstname: 'Lina',
      lastname: 'Fictive',
      email: 'lina@example.com',
      phone: '+33639980043',
      country: 'FR',
      roles: [Role.ACCOUNT_MANAGER],
    ).toJson();

    // CreateMemberDto côté API (forbidNonWhitelisted).
    expect(json.keys.toSet(), {
      'password',
      'firstname',
      'lastname',
      'email',
      'phone',
      'country',
      'roles',
    });
  });

  test('copyWith garde la personne déjà inscrite', () {
    final dto = member(
      existingMemberId: 7,
      firstname: 'Lina',
      lastname: 'Fictive',
      phone: '+33639980043',
      country: 'FR',
    ).copyWith(password: 'x');

    expect(dto.existingMemberId, 7);
    expect(dto.toJson().containsKey('existingMemberId'), isFalse);
  });
}
