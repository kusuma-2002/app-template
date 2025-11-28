/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `OrderTrackerWidget` displays a list of tracking information for an order, showing the delivery status with dates, times, and locations.
///  It utilizes `TrackInfoModel` to represent the tracking data, `ScreenUtil` for responsive design.
/// custom widgets for organizing the display of each tracking point with associated activity and details in a timeline format.

/// Modifications:
///
///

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
                  color:
                      isStart ? Colors.transparent : ColorConstants.greenColor,
                ),
                Container(
                  height: 15.r,
                  width: 15.r,
                  decoration: BoxDecoration(
                    color: ColorConstants.greenColor,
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
                      color: ColorConstants.greenColor,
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



// {
//   "tracking_data": {
//     "track_status": 1,
//     "shipment_status": 15,
//     "shipment_track": [
//       {
//         "id": 369919674,
//         "awb_code": "76861830415",
//         "courier_company_id": 55,
//         "shipment_id": 416786606,
//         "order_id": 418609354,
//         "pickup_date": null,
//         "delivered_date": null,
//         "weight": "1",
//         "packages": 1,
//         "current_status": "Pickup Rescheduled",
//         "delivered_to": "Hyderabad",
//         "destination": "Hyderabad",
//         "consignee_name": "Kiddos",
//         "origin": "Hyderabad",
//         "courier_agent_details": null,
//         "courier_name": "Blue Dart Surface",
//         "edd": "2023-10-14 00:00:00",
//         "pod": "Not Available",
//         "pod_status": "",
//         "rto_delivered_date": "NA"
//       }
//     ],
//     "shipment_track_activities": [
//       {
//         "date": "2023-10-11 03:02:00",
//         "status": "544-T-PU",
//         "activity": "AUTO PICKUP REGISTERED",
//         "location": "BLUE DART CENTRE",
//         "sr-status": "NA",
//         "sr-status-label": "NA"
//       },
//       {
//         "date": "2023-10-11 03:02:00",
//         "status": "500-S-PU",
//         "activity": "PICKUP HAS BEEN REGISTERED",
//         "location": "HITECH CITY",
//         "sr-status": "NA",
//         "sr-status-label": "NA"
//       },
//       {
//         "date": "2023-10-10 21:53:00",
//         "status": "534-T-PU",
//         "activity": "P/U ON NEXT BUSINESS DAY, NO SHIPMENT",
//         "location": "HITECH CITY",
//         "sr-status": "20",
//         "sr-status-label": "PICKUP EXCEPTION"
//       },
//       {
//         "date": "2023-10-09 17:25:00",
//         "status": "500-S-PU",
//         "activity": "PICKUP HAS BEEN REGISTERED",
//         "location": "HITECH CITY",
//         "sr-status": "NA",
//         "sr-status-label": "NA"
//       },
//       {
//         "date": "2023-10-09 17:18:00",
//         "status": "030-S-PU",
//         "activity": "Online shipment booked",
//         "location": "SECUNDERABAD",
//         "sr-status": "NA",
//         "sr-status-label": "NA"
//       }
//     ],
//     "track_url": "https://shiprocket.co/tracking/76861830415",
//     "etd": "2023-10-12 04:18:49",
//     "qc_response": {
//       "qc_image": "",
//       "qc_failed_reason": ""
//     }
//   }
// }



//inital 
// {
//   "tracking_data": {
//     "track_status": 1,
//     "shipment_status": 3,
//     "shipment_track": [
//       {
//         "id": 370028530,
//         "awb_code": "1091277819716",
//         "courier_company_id": 10,
//         "shipment_id": 417686793,
//         "order_id": 419509616,
//         "pickup_date": null,
//         "delivered_date": null,
//         "weight": "1",
//         "packages": 1,
//         "current_status": "Pickup Generated",
//         "delivered_to": "Mathrusri Nagar",
//         "destination": "Mathrusri Nagar",
//         "consignee_name": "Priyanka",
//         "origin": "Hyderabad",
//         "courier_agent_details": null,
//         "courier_name": "Delhivery",
//         "edd": "2023-10-15 18:15:09",
//         "pod": "Not Available",
//         "pod_status": "",
//         "rto_delivered_date": "NA"
//       }
//     ],
//     "shipment_track_activities": [
//       {
//         "date": "2023-10-11 12:15:08",
//         "status": "X-UCI",
//         "activity": "Manifested - Manifest uploaded",
//         "location": "Hyderabad_Shamshbd_P (Telangana)",
//         "sr-status": "5",
//         "sr-status-label": "MANIFEST GENERATED"
//       }
//     ],
//     "track_url": "https://shiprocket.co/tracking/1091277819716",
//     "etd": "2023-10-13 18:15:11",
//     "qc_response": {
//       "qc_image": "",
//       "qc_failed_reason": ""
//     }
//   }
// }