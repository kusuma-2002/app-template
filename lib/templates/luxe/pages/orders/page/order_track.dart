import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../models/tracking_data_model.dart';

class OrderTrackerWidget extends StatelessWidget {
  final List<TrackingInfoModel> trackList;
  const OrderTrackerWidget({super.key, required this.trackList});

  @override
  Widget build(BuildContext context) {
    Widget customTitle(String text) => Padding(
        padding: EdgeInsets.only(bottom: 5.r),
        child: Text(text,
            textAlign: TextAlign.start,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.bold, fontSize: 15.r)));

    Widget deliveryStatus(
        {required String title,
        required String dateTime,
        required String location}) {
      final date =
          "Date: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(dateTime))}";
      final time =
          "Time: ${DateFormat('hh:mm a').format(DateTime.parse(dateTime))}";
      return Padding(
        padding: EdgeInsets.only(right: 10.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(location,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 13.r)),
            SizedBox(height: 6.r),
            Row(
              children: [
                Text(time,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.5, fontSize: 13.r, color: Colors.black54)),
                const Spacer(),
                Text(date,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.5, fontSize: 13.r, color: Colors.black54)),
              ],
            ),
          ],
        ),
      );
    }

    Widget customContainer(
        {required String title,
        required Widget content,
        bool isEnd = false,
        bool isStart = false}) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: 4.r,
                  height: 5.r,
                  color: isStart
                      ? Colors.transparent
                      : ColorConstantsThemeT3.greenColor,
                ),
                Container(
                  height: 15.r,
                  width: 15.r,
                  decoration: BoxDecoration(
                    color: ColorConstantsThemeT3.greenColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      height: isEnd ? 8.r : 0,
                      width: isEnd ? 8.r : 0,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                if (!isEnd)
                  Expanded(
                    child: Container(
                      width: 4.r,
                      color: ColorConstantsThemeT3.greenColor,
                    ),
                  )
              ],
            ),
            Expanded(
              child: Padding(
                padding:
                    EdgeInsets.only(left: 15.r, bottom: isEnd ? 10.r : 25.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [customTitle(title), content],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: 15.r, right: 15.r, bottom: 40.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.r),
          ...trackList.map((track) {
            final isLast = trackList.length - 1 ==
                trackList
                    .indexWhere((trackData) => trackData.date == track.date);
            final isFirst = 0 ==
                trackList
                    .indexWhere((trackData) => trackData.date == track.date);
            return customContainer(
                isStart: isFirst,
                title: track.activity,
                content: deliveryStatus(
                    title: track.activity,
                    dateTime: track.date,
                    location: track.location),
                isEnd: isLast);
          }).toList(),
        ],
      ),
    );
  }
}
