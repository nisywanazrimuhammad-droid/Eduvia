class Lecturer {
  final String name;
  final String nip;
  final String title;
  final String department;
  final String faculty;
  final String university;
  final String email;
  final String phone;
  bool notifyNewSubmission;
  bool notifyForumDiscussion;
  bool notifyDeadlineReminder;

  Lecturer({
    required this.name,
    required this.nip,
    required this.title,
    required this.department,
    required this.faculty,
    required this.university,
    required this.email,
    required this.phone,
    this.notifyNewSubmission = true,
    this.notifyForumDiscussion = true,
    this.notifyDeadlineReminder = true,
  });

  Lecturer copyWith({
    String? name,
    String? nip,
    String? title,
    String? department,
    String? faculty,
    String? university,
    String? email,
    String? phone,
    bool? notifyNewSubmission,
    bool? notifyForumDiscussion,
    bool? notifyDeadlineReminder,
  }) {
    return Lecturer(
      name: name ?? this.name,
      nip: nip ?? this.nip,
      title: title ?? this.title,
      department: department ?? this.department,
      faculty: faculty ?? this.faculty,
      university: university ?? this.university,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      notifyNewSubmission: notifyNewSubmission ?? this.notifyNewSubmission,
      notifyForumDiscussion: notifyForumDiscussion ?? this.notifyForumDiscussion,
      notifyDeadlineReminder: notifyDeadlineReminder ?? this.notifyDeadlineReminder,
    );
  }

  static List<Lecturer> get demoLecturers => [
        Lecturer(
          name: 'Dr. Ir. Ananda Putri, M.Kom',
          nip: '19850412 201012 2 001',
          title: 'Dosen Tetap Teknik Informatika',
          department: 'Program Studi S1 Teknik Informatika',
          faculty: 'Fakultas Ilmu Komputer',
          university: 'Universitas Eduvia Indonesia',
          email: 'ananda.putri@eduvia.ac.id',
          phone: '+62 812-3456-7890',
        ),
        Lecturer(
          name: 'Prof. Dr. Eng. Budi Rahardjo, M.Sc',
          nip: '19760815 200312 1 002',
          title: 'Guru Besar Rekayasa Perangkat Lunak',
          department: 'Program Studi S1 Teknik Informatika',
          faculty: 'Fakultas Ilmu Komputer',
          university: 'Universitas Eduvia Indonesia',
          email: 'budi.rahardjo@eduvia.ac.id',
          phone: '+62 813-7890-1234',
        ),
        Lecturer(
          name: 'Dr. Hendra Gunawan, S.Kom., M.T.',
          nip: '19890220 201404 1 003',
          title: 'Ketua Lab Basis Data & Sistem Cerdas',
          department: 'Program Studi S1 Sistem Informasi',
          faculty: 'Fakultas Ilmu Komputer',
          university: 'Universitas Eduvia Indonesia',
          email: 'hendra.gunawan@eduvia.ac.id',
          phone: '+62 815-4567-8901',
        ),
        Lecturer(
          name: 'Siti Rahmah, S.T., M.Cs.',
          nip: '19920718 201803 2 004',
          title: 'Dosen UI/UX & Desain Interaksi',
          department: 'Program Studi S1 Desain Komunikasi Visual',
          faculty: 'Fakultas Ilmu Komputer',
          university: 'Universitas Eduvia Indonesia',
          email: 'siti.rahmah@eduvia.ac.id',
          phone: '+62 819-2345-6789',
        ),
      ];
}

