enum NpcRole {
  parent,
  sibling,
  friend,
  partner,
  coworker,
  mentor,
  rival,
  child,
  grandparent,
  uncle,
  cousin,
  nephew,
  grandchild,
  acquaintance,
  bestFriend,
  classmate,
  boss,
  workSpouse,
  fiance,
  spouse,
  ex;

  /// The role that groups a relationship type in the Relations tab.
  static NpcRole forRelationshipType(String typeId) {
    switch (typeId) {
      case 'mother':
      case 'father':
        return NpcRole.parent;
      case 'sibling':
        return NpcRole.sibling;
      case 'grandparent':
        return NpcRole.grandparent;
      case 'uncle_aunt':
        return NpcRole.uncle;
      case 'cousin':
        return NpcRole.cousin;
      case 'child':
        return NpcRole.child;
      case 'nephew_niece':
        return NpcRole.nephew;
      case 'grandchild':
        return NpcRole.grandchild;
      case 'acquaintance':
        return NpcRole.acquaintance;
      case 'friend':
        return NpcRole.friend;
      case 'best_friend':
        return NpcRole.bestFriend;
      case 'classmate':
        return NpcRole.classmate;
      case 'colleague':
        return NpcRole.coworker;
      case 'boss':
        return NpcRole.boss;
      case 'work_spouse':
        return NpcRole.workSpouse;
      case 'situationship':
        return NpcRole.partner;
      case 'boyfriend_girlfriend':
        return NpcRole.partner;
      case 'fiance':
        return NpcRole.fiance;
      case 'spouse':
        return NpcRole.spouse;
      case 'ex':
        return NpcRole.ex;
      default:
        return NpcRole.acquaintance;
    }
  }

  /// What someone is to the player in lives and templates that only have roles.
  String get relationshipTypeId => switch (this) {
    parent => 'mother',
    sibling => 'sibling',
    friend => 'friend',
    partner => 'boyfriend_girlfriend',
    coworker || mentor => 'colleague',
    rival || acquaintance => 'acquaintance',
    child => 'child',
    grandparent => 'grandparent',
    uncle => 'uncle_aunt',
    cousin => 'cousin',
    nephew => 'nephew_niece',
    grandchild => 'grandchild',
    bestFriend => 'best_friend',
    classmate => 'classmate',
    boss => 'boss',
    workSpouse => 'work_spouse',
    fiance => 'fiance',
    spouse => 'spouse',
    ex => 'ex',
  };
}
