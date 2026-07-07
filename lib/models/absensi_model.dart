class AbsensiModel {

  String tanggal;
  String masuk;
  String keluar;
  String status;

  AbsensiModel({
    required this.tanggal,
    required this.masuk,
    required this.keluar,
    required this.status,
  });

  factory AbsensiModel.fromJson(Map<String,dynamic> json){

    return AbsensiModel(

      tanggal: json['tanggal'],
      masuk: json['jam_masuk'],
      keluar: json['jam_keluar'],
      status: json['status'],

    );

  }

}