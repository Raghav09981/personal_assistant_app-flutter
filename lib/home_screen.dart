import 'package:flutter/material.dart';
import 'package:meeting_assistant/add_detail_screen.dart';
import 'package:meeting_assistant/detailScreen.dart';
import 'package:meeting_assistant/provider/personal_assistant_provider.dart';
import 'package:meeting_assistant/utils/app_colors.dart';
import 'package:meeting_assistant/utils/date_time_utils.dart';
import 'package:meeting_assistant/utils/text_style.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  bool shouldFetchMeetings;
  HomeScreen({super.key, this.shouldFetchMeetings = false});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MeetingProvider>(context, listen: false).fetchMeetings();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.shouldFetchMeetings) {
      widget.shouldFetchMeetings = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<MeetingProvider>(context, listen: false).fetchMeetings();
      });
    }
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 90,
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          "Hello!",
          style: AppTextStyles.boldHeadline.copyWith(fontSize: 24),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddMeetingDetailsScreen()),
          );
        },
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Container(
          width: 85,
          height: 85,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6A11CB),
                Color(0xFF2575FC),
              ], // purple-blue gradient
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(Icons.add, size: 32, color: Colors.white)],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<MeetingProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return Center(
                    child: CircularProgressIndicator(color: AppColors.darkBlue),
                  );
                } else if (provider.error != null) {
                  return Center(
                    child: Text(
                      "Something went wrong!!!",
                      style: AppTextStyles.semiBoldHeadline.copyWith(
                        color: AppColors.lightBlue,
                        fontSize: 24,
                      ),
                    ),
                  );
                } else if (provider.meetingData == null) {
                  return Center(
                    child: Text(
                      "No meeting data found",
                      style: AppTextStyles.semiBoldHeadline.copyWith(
                        color: AppColors.lightBlue,
                        fontSize: 24,
                      ),
                    ),
                  );
                } else {
                  final meetingData = provider.meetingData;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Your Past meetings (${meetingData?.data.length})",
                        style: AppTextStyles.semiBoldHeadline.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ListView.separated(
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MeetingRecordingScreen(
                                          meetingId:
                                              meetingData?.data[index].id ?? "",
                                        ),
                                  ),
                                );
                              },
                              child: upcomingMeetingContainer(
                                meetingTitle: meetingData?.data[index].title,
                                location: meetingData?.data[index].location,
                                epochDate: meetingData?.data[index].meetingDate,
                              ),
                            );
                          },
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 12),
                          itemCount: meetingData?.data.length ?? 0,
                        ),
                      ),
                    ],
                  );
                }
                return Container();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget customContainer({
    String? title,
    int? upcomingEvent,
    String? subHeading,
    String? imagePath,
  }) {
    return Container(
      padding: EdgeInsets.only(left: 19, top: 29, bottom: 28, right: 27),
      width: double.maxFinite,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lightBlue, AppColors.darkBlue],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title ?? "",
                style: AppTextStyles.semiBoldHeadline.copyWith(
                  color: AppColors.backgroundColor.withOpacity(0.87),
                ),
              ),
              Text(
                "$upcomingEvent Events",
                style: AppTextStyles.semiBoldHeadline.copyWith(
                  color: AppColors.backgroundColor.withOpacity(0.87),
                ),
              ),
            ],
          ),
          SvgPicture.asset(
            imagePath ?? AppImages.groupPath,
            fit: BoxFit.cover, // Or BoxFit.contain depending on your need
          ),
        ],
      ),
    );
  }

  Widget meetingContainer({
    String? meetingTitle,
    int? epochDate,
    String? location,
  }) {
    return Container(
      height: 150,
      width: 132,
      padding: EdgeInsets.only(
        left: 16,
        top: 13,
        right: 15,
        bottom: 13,
      ), // Add bottom padding
      decoration: BoxDecoration(
        color: AppColors.myLightGrey,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Shrink to fit content
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            location ?? "",
            style: AppTextStyles.smallHeadline.copyWith(
              color: AppColors.darkBlue,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4), // Small space between text lines
          Text(
            meetingTitle ?? "",
            style: AppTextStyles.smallHeadline.copyWith(
              color: AppColors.blackColor,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
          Text(
            DateTimeUtils.formatDate(epochDate ?? 0),
            style: AppTextStyles.smallHeadline.copyWith(
              color: AppColors.lightBlue,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget upcomingMeetingContainer({
    String? meetingTitle,
    int? epochDate,
    String? location,
  }) {
    return Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: AppColors.myLightGrey,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: Offset(0, 4), // Shadow position
          ),
        ],
      ),
      padding: EdgeInsets.only(left: 16, top: 13, right: 15, bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location ?? "",
                  style: AppTextStyles.smallHeadline.copyWith(
                    color: AppColors.darkBlue,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  meetingTitle ?? "",
                  style: AppTextStyles.smallHeadline.copyWith(
                    color: AppColors.blackColor,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  DateTimeUtils.formatDate(epochDate ?? 0),
                  style: AppTextStyles.smallHeadline.copyWith(
                    color: AppColors.lightBlue,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.more_vert, size: 28, color: AppColors.blackColor),
        ],
      ),
    );
  }
}
