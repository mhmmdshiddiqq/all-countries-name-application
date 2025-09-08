class CombinedCountry {
  String? countryName;
  String? capitalCountry;
  int? countryId;
  String? flag;

  CombinedCountry({
    this.countryName,
    this.countryId,
    this.capitalCountry,
    this.flag,
  });

  factory CombinedCountry.fromListCountries(Map<String, dynamic> json) {
    return CombinedCountry(
      countryName: json["name"],
      countryId: json["id"],
      capitalCountry: json["capital"],
      flag: null, // Will be filled later
    );
  }

  // Method to add flag data
  void addFlag(String flagUrl) {
    flag = flagUrl;
  }
}
