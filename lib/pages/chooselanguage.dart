import '/provider/settingprovider.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

class ChooseLanguage extends StatefulWidget {
  const ChooseLanguage({super.key});

  @override
  State<ChooseLanguage> createState() => _ChooseLanguageState();
}

class _ChooseLanguageState extends State<ChooseLanguage> {
  SettingProvider settingProvider = SettingProvider();
  @override
  void initState() {
    settingProvider = Provider.of<SettingProvider>(context, listen: false);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "chooselanguage", true),
      body: Consumer<SettingProvider>(
        builder: (context, profileProvider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      MyText(
                        color: white,
                        text: 'selectlanguage',
                        multilanguage: true,
                        textalign: TextAlign.start,
                        fontsizeNormal: Dimens.textBig,
                        fontwaight: FontWeight.bold,
                        maxline: 1,
                        fontstyle: FontStyle.normal,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLanguage(
                              langName: "English",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'en',
                                  'English',
                                );
                              },
                            ),
                          ),

                          /* Afrikaans */
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildLanguage(
                              langName: "Afrikaans",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'af',
                                  "Afrikaans",
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLanguage(
                              langName: "Arabic",
                              onClick: () {
                                profileProvider.selecteLanguage('ar', "Arabic");
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          /* German */
                          Expanded(
                            child: _buildLanguage(
                              langName: "German",
                              onClick: () {
                                profileProvider.selecteLanguage('de', "German");
                              },
                            ),
                          ),
                        ],
                      ),

                      /* Spanish */
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLanguage(
                              langName: "Spanish",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'es',
                                  "Spanish",
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildLanguage(
                              langName: "French",
                              onClick: () {
                                profileProvider.selecteLanguage('fr', "French");
                              },
                            ),
                          ),
                        ],
                      ),

                      /* French */

                      /* Gujarati */
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLanguage(
                              langName: "Gujarati",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'gu',
                                  "Gujarati",
                                );
                              },
                            ),
                          ),
                          /* Hindi */
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildLanguage(
                              langName: "Hindi",
                              onClick: () {
                                profileProvider.selecteLanguage('hi', "Hindi");
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          /* Indonesian */
                          Expanded(
                            child: _buildLanguage(
                              langName: "Indonesian",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'id',
                                  "Indonesian",
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          /* Dutch */
                          Expanded(
                            child: _buildLanguage(
                              langName: "Dutch",
                              onClick: () {
                                profileProvider.selecteLanguage('nl', "Dutch");
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          /* Portuguese (Brazil) */
                          Expanded(
                            child: _buildLanguage(
                              langName: "Portuguese (Brazil)",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'pt',
                                  "Portuguese (Brazil)",
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          /* Albanian */
                          Expanded(
                            child: _buildLanguage(
                              langName: "Albanian",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'sq',
                                  "Albanian",
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          /* Turkish */
                          Expanded(
                            child: _buildLanguage(
                              langName: "Turkish",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'tr',
                                  "Turkish",
                                );
                              },
                            ),
                          ),
                          /* Vietnamese */
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildLanguage(
                              langName: "Vietnamese",
                              onClick: () {
                                profileProvider.selecteLanguage(
                                  'vi',
                                  "Vietnamese",
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 50),
                      InkWell(
                        onTap: () {
                          LocaleNotifier.of(
                            context,
                          )?.change(profileProvider.valueSe);
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        child: Container(
                          width: MediaQuery.sizeOf(context).width,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colorPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: MyText(
                            color: white,
                            text: 'save',
                            multilanguage: true,
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(child: _buildLanguage(langName: "Kiswahili", onClick: () { profileProvider.selecteLanguage('sw', 'Kiswahili'); })),
                        const SizedBox(width: 20),
                        Expanded(child: _buildLanguage(langName: "Kirundi (Burundi)", onClick: () { profileProvider.selecteLanguage('rn', 'Kirundi (Burundi)'); })),
                      ]),
                    ],
                  ),
                ),
              ),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguage({
    required String langName,
    required Function() onClick,
  }) {
    bool isSelected = settingProvider.languageValue == langName;
    return InkWell(
      onTap: onClick,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width,
        ),
        height: 50,
        padding: const EdgeInsets.only(left: 10, right: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? colorPrimary : black,
          borderRadius: BorderRadius.circular(5),
        ),
        child: MyText(
          color: white,
          text: langName,
          multilanguage: false,
          textalign: TextAlign.center,
          maxline: 1,
          fontwaight: FontWeight.w500,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }
}
