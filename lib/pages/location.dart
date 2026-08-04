import '/provider/location_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:provider/provider.dart';

class Location extends StatefulWidget {
  const Location({super.key});

  @override
  State<Location> createState() => _LocationState();
}

class _LocationState extends State<Location> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late LocationProvider locationProvider;

  void _hideKeyboard() {
    _focusNode.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  @override
  void initState() {
    super.initState();
    locationProvider = Provider.of<LocationProvider>(context, listen: false);
    locationProvider.loadCustomMarker();

    locationProvider.fetchCurrentLocation();
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    locationProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        elevation: 0,
        leading: InkWell(
          splashColor: transparent,
          focusColor: transparent,
          hoverColor: transparent,
          highlightColor: transparent,
          onTap: () {
            Navigator.pop(context);
          },
          child: const Icon(Icons.arrow_back, size: 20, color: white),
        ),
        backgroundColor: appbgcolor,
        surfaceTintColor: transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: transparent,
          systemNavigationBarColor: transparent,
        ),
        title: Consumer<LocationProvider>(
          builder: (context, locationProvider, child) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
              child: GooglePlaceAutoCompleteTextField(
                textEditingController: _controller,
                googleAPIKey: Constant.googleApikey ?? "",
                showError: false,
                textStyle: Utils.googleFontStyle(
                  1,
                  Dimens.textMedium,
                  FontStyle.normal,
                  white,
                  FontWeight.w600,
                ),
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.streetAddress,
                isCrossBtnShown: true,
                inputDecoration: InputDecoration(
                  contentPadding: EdgeInsets.only(top: 4, left: 14),
                  constraints: BoxConstraints(maxHeight: 40),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  fillColor: Theme.of(context).colorScheme.primaryContainer,
                  filled: false,
                  hintText: Locales.string(context, "enterstreet"),
                  hintStyle: Utils.googleFontStyle(
                    1,
                    Dimens.textMedium,
                    FontStyle.normal,
                    black,
                    FontWeight.w400,
                  ),
                ),
                debounceTime: 200,
                isLatLngRequired: true,
                getPlaceDetailWithLatLng: (prediction) async {
                  _hideKeyboard();
                  final double? selectedLat = double.tryParse(
                    prediction.lat ?? "",
                  );
                  final double? selectedLng = double.tryParse(
                    prediction.lng ?? "",
                  );

                  await locationProvider.onSearchPlaceSelected(
                    description: prediction.description ?? "",
                    lat: selectedLat,
                    lng: selectedLng,
                  );
                  Future.delayed(
                    const Duration(milliseconds: 100),
                    _hideKeyboard,
                  );
                },
                itemClick: (prediction) async {
                  _hideKeyboard();
                  final double? selectedLat = double.tryParse(
                    prediction.lat ?? "",
                  );
                  final double? selectedLng = double.tryParse(
                    prediction.lng ?? "",
                  );

                  await locationProvider.onSearchPlaceSelected(
                    description: prediction.description ?? "",
                    lat: selectedLat,
                    lng: selectedLng,
                  );
                  Future.delayed(
                    const Duration(milliseconds: 100),
                    _hideKeyboard,
                  );
                },
                seperatedBuilder: Divider(
                  color: Theme.of(context).colorScheme.surface,
                  thickness: 0.6,
                  height: 4,
                ),
                formSubmitCallback: () {
                  _hideKeyboard();
                },
                itemBuilder: (context, index, prediction) {
                  return Container(
                    color: white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: MyText(
                      color: black,
                      text: prediction.description ?? "",
                      maxline: 3,
                      multilanguage: false,
                      fontsizeNormal: Dimens.textMedium,
                      fontwaight: FontWeight.w500,
                      fontstyle: FontStyle.normal,
                      overflow: TextOverflow.ellipsis,
                      textalign: TextAlign.left,
                    ),
                  );
                },
                language: "en",
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Consumer<LocationProvider>(
          builder: (context, locationProvider, child) {
            return Column(
              children: [
                Expanded(child: googleMapData()),
                Container(
                  width: MediaQuery.sizeOf(context).width,
                  padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                  decoration: const BoxDecoration(color: white),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      MyText(
                        color: colorPrimaryDark,
                        text: "where_do_you_want",
                        maxline: 2,
                        multilanguage: true,
                        fontsizeNormal: Dimens.textBig,
                        fontwaight: FontWeight.w500,
                        fontstyle: FontStyle.normal,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.left,
                      ),
                      MyText(
                        color: colorPrimaryDark,
                        text: (locationProvider.fullAddress.toUpperCase()),
                        maxline: 4,
                        multilanguage: false,
                        fontsizeNormal: Dimens.textMedium,
                        fontwaight: FontWeight.w600,
                        fontstyle: FontStyle.normal,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.left,
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        splashColor: transparent,
                        focusColor: transparent,
                        hoverColor: transparent,
                        highlightColor: transparent,
                        onTap: () {
                          Navigator.pop(context, {
                            "full_address": locationProvider.fullAddress,
                            "address": locationProvider.address,
                            "area": locationProvider.area,
                            "city": locationProvider.city,
                            "state": locationProvider.state,
                            "country": locationProvider.country,
                            "pin_code": locationProvider.pinCode,
                            "latitude": locationProvider.latitude,
                            "longitude": locationProvider.longitude,
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 400),
                          width: MediaQuery.of(context).size.width,
                          height: 45,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colorPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: MyText(
                            color: white,
                            text: "save",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            multilanguage: true,
                            fontwaight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget googleMapData() {
    return Stack(
      children: [
        GoogleMap(
          zoomGesturesEnabled: false,
          mapType: locationProvider.currentMapType,
          onMapCreated: (GoogleMapController controller) {
            locationProvider.mapController = controller;
          },

          zoomControlsEnabled: false,
          compassEnabled: true,
          rotateGesturesEnabled: true,
          scrollGesturesEnabled: true,
          initialCameraPosition: CameraPosition(
            target: locationProvider.currentLatLng,
            zoom: 20,
          ),
          markers: locationProvider.markers,
          onTap: locationProvider.onMapTapped,
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
        ),
        Positioned(
          top: 10,
          left: 20,
          child: InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            onTap: () {
              locationProvider.fetchCurrentLocation();
            },
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: white,
                shape: BoxShape.circle,
              ),
              child: const FaIcon(
                FontAwesomeIcons.locationCrosshairs,
                size: 20,
                color: colorPrimary,
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 20,
          child: InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            onTap: () {
              locationProvider.toggleMapType();
            },
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: white,
                shape: BoxShape.circle,
              ),
              child: const FaIcon(
                FontAwesomeIcons.map,
                size: 20,
                color: colorPrimary,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: 20,
          child: Column(
            spacing: 10,
            children: [
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  locationProvider.zoomIn();
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                  ),
                  child: FaIcon(
                    FontAwesomeIcons.plus,
                    size: 20,
                    color: colorPrimary,
                  ),
                ),
              ),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  locationProvider.zoomOut();
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                  ),
                  child: FaIcon(
                    FontAwesomeIcons.minus,
                    size: 20,
                    color: colorPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
