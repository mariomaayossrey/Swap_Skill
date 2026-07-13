import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

import '../managers/profile_image_handler.dart';

class ProfileImageWidget extends StatelessWidget {
  final ProfileImageHandler imageHandler;
  final VoidCallback onImageChanged;

  const ProfileImageWidget({
    super.key,
    required this.imageHandler,
    required this.onImageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      width: 130.r,
      height: 130.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [AppColors.darkPrimaryColor.withOpacity(0.3), AppColors.darkAccentColor.withOpacity(0.2)]
              : [AppColors.primaryColor.withOpacity(0.2), AppColors.secondaryColor.withOpacity(0.1)],
        ),
        boxShadow: [
          BoxShadow(
            color: (isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor).withOpacity(0.3),
            blurRadius: 20.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildProfileImageContainer(isDarkMode, context),
          _buildCameraOverlay(context),
          if (imageHandler.isImageLoading) _buildLoadingOverlay(),
          _buildEditBadge(),
        ],
      ),
    );
  }

  Widget _buildProfileImageContainer(bool isDarkMode, BuildContext context) {
    return Container(
      width: 120.r,
      height: 120.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isDarkMode ? AppColors.darkSurface : Colors.white, width: 4.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.2),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: imageHandler.isImageLoading
            ? Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
          ),
        )
            : imageHandler.getImageProvider() != null
            ? GestureDetector(
          onTap: () => _showImageZoom(context, isDarkMode),
          child: Image(image: imageHandler.getImageProvider()!, fit: BoxFit.cover),
        )
            : _buildDefaultAvatar(isDarkMode),
      ),
    );
  }

  Widget _buildDefaultAvatar(bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [AppColors.darkPrimaryColor.withOpacity(0.3), AppColors.darkAccentColor.withOpacity(0.1)]
              : [AppColors.primaryColor.withOpacity(0.3), AppColors.accentColor.withOpacity(0.1)],
        ),
      ),
      child: Icon(
        Icons.person,
        size: 50.sp,
        color: (isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor).withOpacity(0.5),
      ),
    );
  }

  Widget _buildCameraOverlay(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(60.r),
          onTap: () => imageHandler.showImagePickerDialog(context),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.4),
            ),
            child: Center(
              child: Icon(Icons.camera_alt, color: Colors.white, size: 28.sp),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      width: 120.r,
      height: 120.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withOpacity(0.5),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }

  Widget _buildEditBadge() {
    return Positioned(
      bottom: 0,
      right: 0,
      child: Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.accentColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(Icons.edit, size: 16.sp, color: Colors.white),
      ),
    );
  }

  void _showImageZoom(BuildContext context, bool isDarkMode) {
    final imageProvider = imageHandler.getImageProvider();
    if (imageProvider == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(20.w),
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildZoomHeader(isDarkMode, context),
              Expanded(
                child: PhotoView(
                  imageProvider: imageProvider,
                  minScale: PhotoViewComputedScale.contained * 0.8,
                  maxScale: PhotoViewComputedScale.covered * 3,
                  initialScale: PhotoViewComputedScale.contained,
                  backgroundDecoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkBackground : Colors.white,
                  ),
                  loadingBuilder: (context, event) => Center(
                    child: CircularProgressIndicator(color: AppColors.primaryColor),
                  ),
                ),
              ),
              _buildZoomFooter(isDarkMode),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZoomHeader(bool isDarkMode, BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20.r), topRight: Radius.circular(20.r)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Profile Picture',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
              fontFamily: 'Tajawal',
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: AppColors.primaryColor),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomFooter(bool isDarkMode) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.grey[50],
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20.r), bottomRight: Radius.circular(20.r)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.zoom_in, size: 16.sp, color: AppColors.primaryColor),
          SizedBox(width: 8.w),
          Text(
            'Pinch to zoom',
            style: TextStyle(
              fontSize: 14.sp,
              color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }
}