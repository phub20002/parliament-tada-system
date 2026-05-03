class RAList {
  static const List<Map<String, String>> approvedRAs = [
    {'ra': 'Bina Gurung', 'mp': 'Tshewang Rinzin', 'constituency': 'South Thimphu Thromde'},
    {'ra': 'Budha Maya Rai', 'mp': 'Tshering Penjor', 'constituency': 'Dewathang Gomdar'},
    {'ra': 'Cheki Yangzom', 'mp': 'Kuenga Dorji', 'constituency': 'Nyishog Saephu'},
    {'ra': 'Daw Tshering', 'mp': 'Lhakpa Tshering Tamang', 'constituency': 'Sergithang Tsrangtoed'},
    {'ra': 'Dawa Phuntsho', 'mp': 'Damche Tenzin', 'constituency': 'Thrimshing Kangpar'},
    {'ra': 'Deki Choden', 'mp': 'Tashi Tenzin', 'constituency': 'Radhi Sagteng'},
    {'ra': 'Deki Pelden', 'mp': 'Tempa Doeji', 'constituency': 'Maenbi Tsaenkhar'},
    {'ra': 'Hari Chandra Dhakal', 'mp': 'Harka Singh Tamang', 'constituency': 'Gelegphu'},
    {'ra': 'Jigme Tenzin', 'mp': 'Rinchen Wangdi', 'constituency': 'Bartsham Shongphu'},
    {'ra': 'Karma Gyeltshen', 'mp': 'Yeshey Jamtsho', 'constituency': 'Nanong Shumar'},
    {'ra': 'Kezang Wangmo', 'mp': 'Kamal Bahadur Gurung', 'constituency': 'Kilkhorthang Mendrelgang'},
    {'ra': 'Kinley Dorji', 'mp': 'Namgay Wangchuk', 'constituency': 'Lingmukha Toedwang'},
    {'ra': 'Kinley Pema', 'mp': 'Naiten Wangchuk', 'constituency': 'Monggar'},
    {'ra': 'Kinley Zangmo', 'mp': 'Dorji Wangmo', 'constituency': 'Kengkhar Weringla'},
    {'ra': 'Kinzang Wangdi', 'mp': 'Tek Bahadur Rai', 'constituency': 'Shompangkha'},
    {'ra': 'Leki Dorji', 'mp': 'Wangdi Drukpa', 'constituency': 'Boomdeling Jamkhar'},
    {'ra': 'Lhakpa Dorji', 'mp': 'Pema Drukpa', 'constituency': 'Khamaed Lunana'},
    {'ra': 'Menuka Subedi', 'mp': 'Hon. Sangay Khandu', 'constituency': 'Tashichhoeling'},
    {'ra': 'Passang Lhamo', 'mp': 'Loday Tshelen', 'constituency': 'Gangzur Minjey'},
    {'ra': 'Passang Lhamo Tamang', 'mp': 'Sonam Dorji', 'constituency': 'Drukjeygang Tseza'},
    {'ra': 'Phub Tshering', 'mp': 'Sonam Rinchen', 'constituency': 'Chhumig Ura'},
    {'ra': 'Rinchen Zangmo', 'mp': 'Lamdra Wangdi', 'constituency': 'Nganglam'},
    {'ra': 'San Man Subba', 'mp': 'Lam Dorji', 'constituency': 'Wamrong'},
    {'ra': 'Sangay Dendup', 'mp': 'Phuntsho Dendup', 'constituency': 'Nubi Tangsibji'},
    {'ra': 'Sangay Wangchuk', 'mp': 'Kuenzang Thinley', 'constituency': 'Chhoekhor Tang'},
    {'ra': 'Sonam Choden', 'mp': 'Pempa', 'constituency': 'Bongo Chapchha'},
    {'ra': 'Sonam Tshomo', 'mp': 'Rinzin Dorji', 'constituency': 'Phuentshogling'},
    {'ra': 'Suk Raj Mongar', 'mp': 'Lhaba Lhaba', 'constituency': 'Khaloed Laya'},
    {'ra': 'Tashi Tobgay', 'mp': 'Ugyen Lama', 'constituency': 'Dophuchen Tading'},
    {'ra': 'Thinley Choden', 'mp': 'Namgay Dorji', 'constituency': 'Draagteng Langthil'},
    {'ra': 'Thinley Yangzom', 'mp': 'Sangay Thinley', 'constituency': 'Khar Yurung'},
    {'ra': 'Tshering Dema', 'mp': 'Sonam Tashi', 'constituency': 'Lamgong Wangchang'},
    {'ra': 'Tshewang Gyeltshen', 'mp': 'Lhendup Wangdi', 'constituency': 'Bji Kar-tshog Uesu'},
    {'ra': 'Yeshey Dorji', 'mp': 'Namgay Dorji', 'constituency': 'Khamdang Ramjar'},
    {'ra': 'Yeshi Pelzom', 'mp': 'Kinzang Wangchuk', 'constituency': 'Dramedtse Ngatshang'},
  ];

  static bool isApprovedRA(String name) {
    return approvedRAs.any(
      (ra) => ra['ra']!.toLowerCase().trim() == name.toLowerCase().trim(),
    );
  }

  static Map<String, String>? getRADetails(String name) {
    try {
      return approvedRAs.firstWhere(
        (ra) => ra['ra']!.toLowerCase().trim() == name.toLowerCase().trim(),
      );
    } catch (e) {
      return null;
    }
  }
}
