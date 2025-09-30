import 'package:car_test/screen/addcar_screens/addcar_screen.dart';
import 'package:car_test/utils/common_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../utils/Colors.dart';
import '../utils/Dark_lightmode.dart';
import '../utils/fontfameli_model.dart';
import '../model/citylist_modal.dart';

class LocationController extends GetxController {
  TextEditingController locationController = TextEditingController();
  CityList? cities;
  late ColorNotifire notifire;
  DateTime? sdate;
  DateTime? edate;
  String dropId = "";

  set dController(DateRangePickerController dController) {}

  Future<dynamic> commonBottomSheet(BuildContext context) {
    notifire =
        ColorNotifire(); // أو Provider.of<ColorNotifire>(context, listen: false)
    return showModalBottomSheet(
      enableDrag: false,
      isDismissible: false,
      isScrollControlled: true,
      backgroundColor: notifire.getbgcolor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
      context: context,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height / 1.2,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Scaffold(
              backgroundColor: notifire.getbgcolor,
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Find Available Car".tr,
                        style: TextStyle(
                          fontFamily: FontFamily.europaBold,
                          fontSize: 18,
                          color: notifire.getwhiteblackcolor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TypeAheadField<City>(
                        textFieldConfiguration: TextFieldConfiguration(
                          controller: locationController,
                          decoration: InputDecoration(
                            hintText: "Search Location".tr,
                            hintStyle: TextStyle(color: notifire.getgreycolor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        suggestionsCallback: (pattern) {
                          if (pattern.isEmpty) return <City>[];
                          return (cities?.citylist ?? [])
                              .cast<City>()
                              .where((city) => city.title
                                  .toLowerCase()
                                  .contains(pattern.toLowerCase()))
                              .toList(growable: false);
                        },
                        itemBuilder: (context, City city) {
                          return ListTile(
                            title: Text(
                              city.title,
                              style:
                                  TextStyle(color: notifire.getwhiteblackcolor),
                            ),
                          );
                        },
                        onSuggestionSelected: (City city) async {
                          locationController.text = city.title;
                          dropId = city.id;

                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('lId', city.id);
                          await prefs.setString('locationName', city.title);
                        },

                        // 🔑 البحث يبدأ من حرفين
                        minCharsForSuggestions: 2,

                        // لو ما لقى نتائج
                        noItemsFoundBuilder: (context) => Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text("No locations found".tr,
                              style: TextStyle(color: notifire.getgreycolor)),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Select trip date'.tr,
                        style: TextStyle(
                          fontFamily: FontFamily.europaBold,
                          fontSize: 18,
                          color: notifire.getwhiteblackcolor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SfDateRangePicker(
                        enablePastDates: false,
                        selectionMode: DateRangePickerSelectionMode.range,
                        onSelectionChanged:
                            (DateRangePickerSelectionChangedArgs args) {
                          sdate = args.value.startDate;
                          edate = args.value.endDate;
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50)),
                          backgroundColor: onbordingBlue,
                          fixedSize: Size(Get.width, 50),
                        ),
                        onPressed: () async {
                          if (locationController.text.isEmpty) {
                            Fluttertoast.showToast(
                                msg: "You haven't entered location.".tr);
                          } else if (sdate == null || edate == null) {
                            Fluttertoast.showToast(
                                msg: "You haven't selected pickup/drop date."
                                    .tr);
                          } else {
                            Get.back(result: {
                              "location": locationController.text,
                              "dropId": dropId,
                              "startDate": sdate,
                              "endDate": edate,
                            });
                          }
                        },
                        child: Text(
                          'Search'.tr,
                          style: const TextStyle(
                              fontFamily: FontFamily.europaBold,
                              color: Colors.white,
                              fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  cityList() {}
}
