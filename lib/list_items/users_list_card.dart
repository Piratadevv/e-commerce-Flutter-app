import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/models/users_list_model.dart';
import '../utilities/constants.dart';

class UsersListCard extends StatelessWidget {
  final List<User> usersList;
  final int index;

  const UsersListCard({Key? key, required this.usersList, required this.index}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    User userInfo = usersList.elementAt(index);

    return Container(
      margin: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(userInfo.name ?? '', style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",true)),
          Text(userInfo.email ?? '', style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",false)),

          // FIXED: Shows "Street, City" instead of "Instance of Address"
          Text(
              "${userInfo.address?.street ?? ''}, ${userInfo.address?.city ?? ''}",
              style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",false)
          ),

          Text(userInfo.phone ?? '', style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",false)),
          Text(userInfo.website ?? '', style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",false)),

          // FIXED: Shows "Company Name" instead of "Instance of Company"
          Text(
              userInfo.company?.name ?? '',
              style: kNormalTextStyle(18.0,kPrimaryTextColor,"Inter",false)
          ),
        ],
      ),
    );
  }
}