import 'package:dio/dio.dart';
import 'package:appscrip_task_management/api/dio_client.dart';
import 'package:appscrip_task_management/services/profile/model/entry_mdel.dart';
import 'package:appscrip_task_management/services/profile/model/profile_model.dart';
import 'package:appscrip_task_management/view/utility/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../view/utility/Utils.dart';

class ProfileBloc {
  getProfileDetails({required String userID}) async {
    try {
      if (await Utils.isNetWorkConnected()) {
        final response = await DioClient(Dio()).get(
          "${Endpoints.baseURl + Endpoints.profileUrl}/$userID",
          options: Options(headers: {'x-api-key': 'reqres-free-v1'}),
        );

        if (response != null) {
          ProfileEntryModel profileEntryModel = ProfileEntryModel();
          ProfileModel model = ProfileModel.fromJson(response.data);
          profileEntryModel.profileModel = model;
        } else {
          ProfileModel();
        }
      } else {
        Utils.showToast("No Internet Connection");
        ProfileModel();
      }
    } catch (e) {
      Utils.showLog("Error in response API", e.toString());
      ProfileModel();
    }
  }
}
