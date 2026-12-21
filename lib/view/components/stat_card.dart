import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:mergewarden/model/goal_data.dart';
import 'package:mergewarden/model/knowledge_base.dart';
import 'package:mergewarden/model/requirements.dart';
import 'package:mergewarden/model/target_item.dart';
import 'package:mergewarden/utils/calculator.dart';
import 'package:mergewarden/utils/colors.dart';
import 'package:mergewarden/utils/constants.dart';
import 'package:mergewarden/utils/extension.dart';
import 'package:mergewarden/utils/hive_provider.dart';
import 'package:mergewarden/utils/mg_models.dart';
import 'package:mergewarden/utils/strings.dart';
import 'package:mergewarden/view/components/info_button.dart';
import 'package:mergewarden/view/home.dart';
import 'package:mergewarden/view/inventory_form.dart';

class CalculateMe{
  final String chain;
  final String count;
  final String stage;
  final String potion;
  CalculateMe({
    required this.stage, required this.chain,
    required this.count, required this.potion,
  });
}
class Capacitor{
  final String chain;
  final List<Breakup> stages;
  final bool merge5;
  Capacitor({ required this.chain,
    required this.merge5, required this.stages,
  });
}

class CentralStatsCard extends StatefulWidget {
  const CentralStatsCard({super.key, this.data, });
  final CalculateMe? data;

  @override
  State<CentralStatsCard> createState() => _CentralStatsCardState();
}

class _CentralStatsCardState extends State<CentralStatsCard> {
  TargetItem? targetItem;
  Capacitor? capacityItem;
  TextEditingController chainController = TextEditingController();
  TextEditingController countController=TextEditingController();
  TextEditingController stageController=TextEditingController();
  TextEditingController potionController=TextEditingController();
  Map<int, int> tempInventory={};



  @override
  void initState() {
    if(widget.data!=null) {
      chainController.text=widget.data!.chain;
      countController.text=widget.data!.count;
      stageController.text=widget.data!.stage;
      potionController.text=widget.data!.potion;
    }
    super.initState();
  }

  @override
  void dispose() {
    chainController.dispose();
    countController.dispose();
    stageController.dispose();
    potionController.dispose();
    super.dispose();
  }
  Future<void> calculateCapacity() async {

    var merge5Only = HiveProvider.appBox.get('merge5Checkbox')??false;
    String? chainId=HiveProvider.appBox.get('chain');
    if(chainId==null)  {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not find chain of this ID.')));
      return;
    }
    int index=mergeChains.indexWhere((element) => element.id.value==chainId,);
    if(index==-1)  {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not find chain of this ID.')));
      return;
    }
      if(tempInventory.isEmpty)  {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Filling in stage details mandatory.')));
        return;
    }
    MergeChain data=mergeChains[index];
      // print(tempInventory);
      Iterable<MergeItem> iterable=data.items.where((element) =>tempInventory.keys.contains(element.stage) ,);
      Map capacityMapped={};
      for(MergeItem e in iterable) {
       capacityMapped.putIfAbsent(e.stage,() => e.capacity,);
      }

      // print(capacityMapped);
    List<Breakup> capacityBreakdown = MergeCalculator.getCapacityBreakdown(tempInventory,capacityMapped);
      int total=0;
      for(var item in capacityBreakdown){
        total+= item.count*item.potions;
      }
      if(['chain:Wood-Storage','chain:Coin-Storage'].contains(chainId)) {total+=100;}
    setState(() {
      capacityItem=Capacitor(chain: chainId, merge5: merge5Only, stages: capacityBreakdown);
      targetItem=TargetItem(merge5: false, has0: false, count:total, stage: 0, isWildlife: false,chainId: chainId);
    });
    await HiveProvider().putBreakDown(capacityBreakdown);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                if(context.isDesktop)  TextLogo(),
                if(context.isDesktop) const SizedBox(width: 20),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ValueListenableBuilder(
                      valueListenable: HiveProvider.appBox.listenable(keys: ['type']),
                      builder: (context,data,_) {
                        return ActionChip(
                            tooltip: 'Basic Item Calculator',
                            side: data.get('type')=='items'?BorderSide(color: cCard,width: 2):null,
                            onPressed: () async {
                              await  HiveProvider.appBox.put('type', 'items');
                              await  HiveProvider.appBox.put('chain', null);
                              HiveProvider.session.delete(sBreakdownKey);
                              stageController.clear();
                              countController.clear();
                              chainController.clear();

                              setState(() {
                              targetItem=null;
                              capacityItem=null;
                              tempInventory={};
                              });
                              },
                            label: Text('Items')
                        );
                      }
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child:ValueListenableBuilder(
                      valueListenable: HiveProvider.appBox.listenable(keys: ['type']),
                      builder: (context,data,_) {
                        return ActionChip(
                          tooltip: 'Basic Wildlife Calculator',
                          label: Text('Wildlife'),
                          side: data.get('type')=='wildlife'?BorderSide(color: cCard,width: 2):null,
                          onPressed: () async {
                            await  HiveProvider.appBox.put('type', 'wildlife');
                            HiveProvider.session.delete(sBreakdownKey);
                            stageController.clear();
                            countController.clear();
                            chainController.clear();
                            setState(() {
                              targetItem=null;
                              capacityItem=null;
                              tempInventory={};
                            });
                            },
                        );
                      }
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child:ValueListenableBuilder(
                      valueListenable: HiveProvider.appBox.listenable(keys: ['type']),
                      builder: (context,data,_) {
                        return ActionChip(
                          tooltip: 'Capacity Calculator',
                          label: Text('Capacity'),
                          side: data.get('type')=='capacity'?BorderSide(color: cCard,width: 2):null,
                          onPressed: () async {
                            await  HiveProvider.appBox.put('type', 'capacity');
                            HiveProvider.session.delete(sBreakdownKey);
                            stageController.clear();
                            countController.clear();
                            chainController.clear();
                            setState(() {
                              targetItem=null;
                              capacityItem=null;
                              tempInventory={};
                            });
                            },
                        );
                      }
                  ),
                ),
              ],
            ),
          ),

        Padding(
          padding: EdgeInsetsGeometry.symmetric(vertical: 5),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal:context.isDesktop?MediaQuery.of(context).size.width*0.15:18),
          child: CardBox(

            child: targetItem==null?ValueListenableBuilder(
                valueListenable: HiveProvider.appBox.listenable(keys: ['type','chain']),
                builder: (context,data,_) {
                var currentType = data.get('type');
                bool isCapacity=currentType=='capacity';
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(),
                        Semantics(
                          label: 'Merge Gardens Calculator Header',
                          child: Text('${isCapacity?'Capacity':'Merge'} Calculator',
                            style:  TextStyle(fontSize:context.isDesktop?30:20,
                                fontWeight: FontWeight.bold),),
                        ),

                        InfoButton(
                          onPressed:showExplainerDialog,
                        ),
                      ],
                    ),
                    Builder(
                        builder: (context) {
                          bool isWildlife=currentType=='wildlife';

                          if(isWildlife){
                            // chainController = TextEditingController()..text='Wildlife';
                            // data.put('chain',chainController.text);

                          }
                          else {
                            chainController.clear();
                          }
                          return AsteriskWidget(
                            showAsterisk: isCapacity,
                            child: Container(
                              margin: const EdgeInsets.all(8.0),

                              key: ValueKey(currentType),
                              child: Semantics(
                                label: 'Merge Gardens Calculation Chain Autocomplete',
                                child: Autocomplete<String>(
                                  optionsBuilder: (TextEditingValue textEditingValue) {
                                    if (textEditingValue.text.isEmpty) {
                                      return const Iterable<String>.empty();
                                    }
                                    if(isWildlife) {
                                      return wildlifeList.where((String option) {
                                      return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                                    });
                                    }
                                    else if(isCapacity){
                                      return chainsForCapacity.map((e) => e['name'].toString(),).where((String option) {
                                        return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                                      });
                                    }
                                      return chainsForCalc.map((e) => e['name'].toString(),).where((String option) {
                                      return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                                    });
                                  },
                                  optionsViewBuilder: (context, onSelected, options) {
                                    return Material(
                                      color: cLightBackground,
                                      surfaceTintColor: cCreme,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemExtent: 50,
                                        itemCount: options.length,
                                        itemBuilder: (context, index) {
                                          final option = options.elementAt(index);
                                          return ListTile(
                                            title: Text(option),
                                            onTap: () => onSelected(option),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                  // displayStringForOption: (option) => option,
                                  onSelected: (String selection) {
                                    if(HiveProvider.appBox.get('type')=='wildlife')
                                      {
                                        HiveProvider.appBox.put('chain', selection.replaceAll(' ', ''));
                                        return;
                                      }
                                  var chainId = chainsForCalc.firstWhere((element) => element['name']== selection)['id'];
                                    // print('You selected: $selection and $chainId');
                                  HiveProvider.appBox.put('chain', chainId);

                                  // if(isCapacity){
                                   setState(() {

                                   tempInventory= {};
                                   });

                                  // }

                                  },
                                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                                    // chainController=controller;
                                    return TextField(
                                      controller: controller,
                                      focusNode: focusNode,
                                      decoration:  InputDecoration(
                                        labelText: '${isWildlife?'Wildlife':'Chain'} Name',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15.0),
                                        ),),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        }
                    ),
                    if(!isCapacity)
                    AsteriskWidget(
                      child: ValueListenableBuilder(
                          valueListenable: HiveProvider.appBox.listenable(keys: ['chain','type']),
                          // key: ValueKey(null),
                          builder: (context,data,_) {
                            bool isWildlife=currentType=='wildlife';
                            String? chainId=data.get('chain')?.toString();
                            // print(chainId);
                            Iterable stages=chainItems[chainId]??[];

                            HiveProvider.appBox.put('chain0', stages.where((element) => element['stage']==0,).isNotEmpty);
                            // print( HiveProvider.appBox.get('chain0',));
                            if(chainId!=null&&stages.isNotEmpty||isWildlife) {
                              return Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15.0),
                                    border: Border.all(color: Color(0xFF000000),width: 0.6)
                                ),
                                margin: EdgeInsets.all(8),
                                child: DropdownButton<int>(
                                  isExpanded: true,
                                  dropdownColor: cLightBackground,
                                  focusColor: cCreme,
                                  value: int.tryParse(stageController.text),
                                  underline: SizedBox(),
                                  onChanged: ( newValue) {
                                    setState(() { stageController.text = (newValue??0) .toString(); });
                                  },
                                  items:isWildlife?List.generate(wildlifeStages.length, (index) => DropdownMenuItem<int>(
                                    value: wildlifeStages[index]['stage'] ,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child:Text( wildlifeStages[index]['name'] ),
                                    ),
                                  )
                                  ): List.generate(stages.length, (index) => DropdownMenuItem<int>(
                                    value: stages.elementAt(index)['stage'],
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text('Stage ${stages.elementAt(index)['stage']}: ${stages.elementAt(index)['name']}'),
                                    ),
                                  ),),
                                ),
                              );
                            } else {
                              return Semantics(
                                label: 'Merge Gardens Calculation Target Stage TextField',
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextFormField(
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'Enter stage of target item',
                                      labelText: 'Target Stage',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15.0),
                                        borderSide: BorderSide()
                                      ),
                                    ),
                                    controller: stageController,
                                  ),
                                ),
                              );
                            }
                          }
                      ),
                    )
                    else InventoryBuilder(
                        key: ObjectKey(tempInventory),
                        stageController: stageController,
                        chainId: data.get('chain'),
                        onChanged: (index, newVal) {
                          setState(() => tempInventory[index] = newVal);
                        },
                        inventory:tempInventory,
                      maxCount: data.get('chain')==null?null:Map.fromEntries(List.generate(chainsForCapacity.firstWhere((element) => element['id']==data.get('chain'),)['stages'],(index) => MapEntry(index, 0),)),
                        isWildlife: false,
                        addInventory: (p0) {
                          tempInventory.putIfAbsent(p0,() =>  1);
                          setState(() {});
                        },
                    ),
                    if(!isCapacity)
                      AsteriskWidget(
                        child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Semantics(
                          label: 'Merge Gardens Calculation Target Count TextField',
                          child:TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Enter number of target items',
                              labelText: 'Target Count',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15.0),
                              ),
                            ),
                            controller: countController,
                          ),
                        ),
                      ),
                      ),
                    if(!isCapacity)
                    ValueListenableBuilder(
                        valueListenable: HiveProvider.appBox.listenable(keys: ['type']),
                        builder: (context,data,_) {
                          bool isWildlife=currentType=='wildlife';
                          if(isWildlife) return SizedBox();
                        return Semantics(
                          label: 'Merge Gardens Calculation Potion TextField',
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'Enter number of potions available',
                                labelText: 'Potion Count',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15.0),
                                    borderSide: BorderSide()
                                ),
                              ),
                              controller: potionController,
                            ),
                          ),
                        );
                      }
                    ),

                    if(!isCapacity)
                      Card(),
                      Container(
                      alignment: Alignment.centerLeft,
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Fields marked with * are mandatory.',style: hintStyle,)
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          ValueListenableBuilder(
                              valueListenable:  HiveProvider.appBox.listenable(keys: ['merge5Checkbox']),
                              builder:(context,data,_) {
                                bool merge5Only=data.get('merge5Checkbox')??false;
                              return Semantics(
                                value: 'Checkbox for Merge 5 Only calculation',
                                child: Checkbox(
                                    value: merge5Only,
                                    activeColor: cCard,
                                    onChanged:(value) => HiveProvider.appBox.put('merge5Checkbox',value),
                                ),
                              );
                            }
                          ),
                          Text('Merge 5 Only')
                        ],
                      ),
                    ),

                    ValueListenableBuilder(
                        valueListenable: HiveProvider.appBox.listenable(keys: ['type']),
                        builder: (context,data,_) {
                          bool isWildlife=currentType=='wildlife';
                          if(!isWildlife) return SizedBox();
                        return Container(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('Advised to check this for maximum benefit.',style: hintStyle,)
                        );
                      }
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      label: 'Merge Gardens Calculation Button',
                      child: TextButton(
                          onPressed: isCapacity?calculateCapacity:() async {
                            String? targetName;
                            if(stageController.text.isEmpty||countController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Filling in target details mandatory.')));
                              return;
                            }
                            var merge5Only = HiveProvider.appBox.get('merge5Checkbox')??false;

                            int? stageCount,stageLevel;
                            stageCount=int.tryParse(countController.text);
                            stageLevel=int.tryParse(stageController.text);
                            if([stageLevel,stageCount].contains(null)) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Numeric values make sense, don\'t they?')));
                              return;
                            }
                            // print('still going ahead?');
                            bool isWildlife=HiveProvider.appBox.get('type')=='wildlife';
                            String? chainId=HiveProvider.appBox.get('chain');

                            // print(chainId);
                            int stageNumber = int.parse(stageController.text);
                            // print(stageNumber);

                            if(chainId!=null&&!isWildlife) {

                              // print(chainItems[chainId]?.first);
                              Map? data=chainItems[chainId]?.where((element) => element['stage']==stageNumber,
                                // orElse: () =>{'name':null,'stage':0,'url':null},
                              ).first;
                              // print(data);
                              targetName=data?['name'];
                              // print(targetName);
                            }
                            setState(() {

                            targetItem=TargetItem(
                              isWildlife:isWildlife ,
                              has0: HiveProvider.appBox.get('chain0')??false,
                                merge5: merge5Only,
                                stageName:isWildlife?wildlifeStages.firstWhere((element) => element['stage']==stageNumber,orElse: () => {'name':'Wildlife','stage':0},)['name']:targetName??'Stage $stageNumber ${'Item'}',
                                chainId: chainId, count: int.tryParse(countController.text)??0,
                                stage: stageNumber
                            );
                          });
                            await HiveProvider().putBreakDown(isWildlife?MergeCalculator.calculateWildlife(targetItem!.stage, targetItem!.count,merge5Only):
                            MergeCalculator.getFullBreakdown(targetItem!.stage, targetItem!.count,int.tryParse(potionController.text)??0,HiveProvider.appBox.get('chain0'),merge5Only)
                            );
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: cCard,
                            padding: EdgeInsets.symmetric(horizontal: 15,vertical: 10)
                          ),
                          child: Text("Calculate!",
                            style: TextStyle(letterSpacing: 1.5, fontSize: 12, fontWeight: FontWeight.bold,color: Colors.white),)
                      ),
                    ),
                  ],
                );
              }
            ): TargetPage(
               isMerge: HiveProvider.appBox.get('type')!='capacity',
              targetItem: targetItem,
                onReset: () {
              setState(() {
                targetItem=null;
                HiveProvider.appBox.delete('chain');
                HiveProvider.appBox.delete('chain0');
                capacityItem=null;
                tempInventory={};
                HiveProvider.session.delete(sBreakdownKey);
              });
            },
              onGoalSet: HiveProvider.appBox.get('type')!='capacity'?() {
                List<Inventory> inventories=[];
                for(int i=1;i<HiveProvider.session.get(sBreakdownKey).length;i++)
                {
                  inventories.add(Inventory.fromJson(HiveProvider.session.get(sBreakdownKey)[i]));
                }
                HiveProvider().putGoal(
                    GoalData(
                        uid: DateTime.now().millisecondsSinceEpoch.toString(),
                        potions: int.tryParse(potionController.text)??0,
                        createdAt: DateTime.now().millisecondsSinceEpoch,
                        targetItem: targetItem!,
                        inventory: inventories
                    )
                );
              }:null,
            ),
          ),
        ),
      ],
    );
  }

  void showExplainerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('How to use Merge Calculator'),
          actionsPadding: EdgeInsets.only(bottom: 10,right: 10),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• Make sure you have selected the correct tab above the form: Items / Wildlife.'),
                const Text('• In the form -'),
                const Text('1. Select your chain: e.g., Oak Trees, Tulips, etc. (Optional)'),
                const Text('2. Enter target level you want to reach.'),
                const Text('3. Enter how many of those items you need.'),
                const Text('4. Enter how many potions you have available. (Optional)'),
                const Text('5. Select whether to calculate merges by 5 only. (If you intend to repeat the target, leave it checked.)'),
                const Divider(height: 30),
                const Text('Example Calculation:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                // Example Table
                Table(
                  border: TableBorder.all(color: Colors.grey.shade300),
                  children: const [
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Input', style: TextStyle(fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Value', style: TextStyle(fontWeight: FontWeight.bold))),
                    ]),
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Chain')),
                      Padding(padding: EdgeInsets.all(8), child: Text('Oak Trees')),
                    ]),
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Target Stage')),
                      Padding(padding: EdgeInsets.all(8), child: Text('4')),
                    ]),
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Target Quantity')),
                      Padding(padding: EdgeInsets.all(8), child: Text('2')),
                    ]),
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Potion Quantity')),
                      Padding(padding: EdgeInsets.all(8), child: Text('1')),
                    ]),
                    TableRow(children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Merge 5 Only')),
                      Padding(padding: EdgeInsets.all(8), child: Text('True')),
                    ]),
                  ],
                ),

                const SizedBox(height: 15),
                const Text('• View Result: All required items will be calculated and broken down per stage, shown below the form.'),
                const SizedBox(height: 15),

                const Text(
                      'NB: If Merge by 5 is unchecked, calculation is optimal, without extras; merge5s till possible, then merge3 as needed. For merge by 5 only, if count is odd, it will be rounded up to accommodate merge5s only. Potions are used starting from highest stage, once per merge(5 or 3).',
                  style: hintStyle,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got it!'),
            ),
          ],
        );
      },
    );
  }
}

class AsteriskWidget extends StatelessWidget {
  const AsteriskWidget({
    super.key,
    required this.child, this.showAsterisk=true,
  });

  final Widget child;
  final bool showAsterisk;

  @override
  Widget build(BuildContext context) {
    if(!showAsterisk) return child;
    return Stack(
    alignment: Alignment.centerLeft,
    children: [
      child,
      Positioned(
        top: 0,
        left: 5,
          child: Text('*')
      )
    ],
                        );
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width:max(MediaQuery.of(context).size.width*0.6,450),
      padding: const EdgeInsets.only(bottom: 15,left: 15,right: 15,top: 10),
      // alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color:Colors.white.withValues(alpha:0.8),
        borderRadius: kBorderRadius15,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.05), blurRadius: 20)],
      ),
      child: child,
    );
  }
}

class LineIndicator extends StatelessWidget {
  const LineIndicator({super.key, required this.value, this.width});
  final double value;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: LinearProgressIndicator(
        color: cCard,
        value: value/100,
      ),
    );
  }
}


class TargetPage extends StatelessWidget {
  const TargetPage({super.key,  this.targetItem, required this.onReset, this.onGoalSet, this.isMerge=true});
  final TargetItem? targetItem;
  final bool isMerge;
  final VoidCallback onReset;
  final VoidCallback? onGoalSet;

  @override
  Widget build(BuildContext context) {
    Widget buttonsList= Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if(onGoalSet!=null)Tooltip(
          message: 'Add As Goal for tracking progress',
          child: TextButton(

            onPressed: onGoalSet,
            child: Text('Add As Goal'),
          ),
        ),
        SizedBox(width: 8,),
        Semantics(
          label: 'Reset calculation',
          child: TextButton(

            onPressed: onReset,
            child: Text('Reset'),
          )
        ),
      ],
    );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Spacer(),
            Semantics(
              label: 'Merge Gardens Calculation Header',
              child: Text('${isMerge?'Merge':'Capacity'} Breakdown',
                style:  TextStyle(fontSize:context.isDesktop?20:15,
                    fontWeight: FontWeight.bold),),
            ),
            Spacer(),
            if(context.screenSize.width>=kDesktopBreak)
              buttonsList
          ],
        ),
        if(context.screenSize.width<kDesktopBreak)
          SizedBox(height: 8,),
        if(context.screenSize.width<kDesktopBreak)
          buttonsList,
        if(!isMerge)
        SizedBox(height: 8,),
        if(!isMerge)
        Semantics(
          label: 'Merge Gardens Calculation Result',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Total Value :',
                style:  TextStyle(
                    fontWeight: FontWeight.bold),),
              Card(
                color: cRed.withAlpha(200),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('${targetItem?.count}',
                    style:  TextStyle(
                        fontWeight: FontWeight.bold),),
                ),
              ),
            ],
          ),
        ),
        if(!isMerge&&['chain:Wood-Storage','chain:Coin-Storage'].contains(targetItem!.chainId))
        SizedBox(height: 8,),
        if(!isMerge &&['chain:Wood-Storage','chain:Coin-Storage'].contains(targetItem!.chainId))
        Semantics(
          label: 'Merge Gardens Calculation Result Bonus',
          child: Text('You get starter bonus of 100 capacity, which is accounted for in total.'),
        ),
      ],
    );
  }
}

class TargetItemView extends StatelessWidget {
  const TargetItemView({
    super.key,
    required this.targetItem, this.width, this.height,
  });

  final TargetItem? targetItem;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    var heightValue =height?? MediaQuery.of(context).size.height*0.3;
    var assetName = '';
    if(targetItem?.chainId!=null){
      if(targetItem?.isWildlife==false) {
        assetName ='items/Stage_${targetItem?.stage}_-_${targetItem?.stageName?.replaceAll(' ', '_')}';
      } else {
        assetName='wildlife/${targetItem?.chainId}${targetItem?.stage}';
      }
    }
    else {
      if(targetItem?.isWildlife==false) {
        assetName ='book';
      } else {
        assetName='wildlife';
      }
    }
    return SizedBox(
      width: width??MediaQuery.of(context).size.width,
      child: Column(

        children: [
          if(targetItem!.chainId!=null)

            Semantics(
              label: 'Merge Gardens Target Item',
              child: StageItemImage(heightValue: heightValue, assetName: assetName),
            ),
          const SizedBox(height: 20),

          Semantics(
            label: 'Merge Gardens Target Text',
            child: Text(
              (targetItem?.stageName??targetItem?.chainId).toString(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w200, color: Color(0xFF2C3E50),),
            ),
          ),
        ],
      ),
    );
  }
}

class StageItemImage extends StatelessWidget {
  const StageItemImage({
    super.key,
     this.heightValue,
    required this.assetName, this.borderRadius,
  });

  final double? heightValue;
  final BorderRadius? borderRadius;
  final String assetName;

  Widget  image() =>Image.asset('assets/$assetName.webp',
    fit: BoxFit.contain,
    height: heightValue,
    width: heightValue,
    errorBuilder: (context, error, stackTrace) => Image.asset('assets/mystery.webp',height: heightValue,width: heightValue,),
  );


  @override
  Widget build(BuildContext context) {
    return Card(
      color: cCard,
      child:  Container(
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: borderRadius??kBorderRadius15,
            ),
            child:image(),
      )
    );
  }
}


class LevelCard extends StatelessWidget {
  final int level;
  final int count;
  final int potions;
  final bool isWildlife;
  final bool isCapacity;
  final String? chainId;
  const LevelCard({super.key, required this.level, this.chainId, this.count=0, this.isWildlife=false, this.potions=0, required this.isCapacity});

  @override
  Widget build(BuildContext context) {
    Map? data=chainItems[chainId]?.where((element) => element['stage']==level,
      // orElse: () => {'name':"Stage $level"},
    ).first;
   String title=data?['name']??'Stage $level';
   // print(isWildlife);
   // print(chainId.runtimeType);
    if (isWildlife) {
      if (level == 45) {
        title = "Magnificent Eggs";
      } else  if(level==0){
        title = "Eggs";
      }
    }
    var showStage = !(title.contains('Stage')||title.contains('Eggs'));
    // Locale browserLocale = WidgetsBinding.instance.platformDispatcher.locale;
    Locale currentLocale = Localizations.localeOf(context);
    // print(currentLocale);
    var stageStyle= TextStyle(fontWeight: FontWeight.bold,color: Colors.black);
    final formatter = NumberFormat.compact(locale:currentLocale.toString());
    final formattedNumber = formatter.format(count);
    return Semantics(
      label: 'Merge Gardens Calculation Stage $level Item',
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.8),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(showStage?'Stage $level':title,textAlign: TextAlign.center, style: showStage?const TextStyle(color: Colors.grey):stageStyle),

                if(chainId!=null)
                  StageItemImage(assetName: isWildlife?chainId!=null?'wildlife/$chainId$level':'wildlife':'items/Stage_${level}_-_${title.replaceAll(' ', '_')}',heightValue: kMinInteractiveDimension,),
                if(showStage)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: FittedBox(child: Text(title, style: stageStyle,maxLines: 1,)),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          margin: showStage?null:const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: cCard,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(formattedNumber, style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
                        ),
                    if(isCapacity)
                    Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          margin: showStage?null:const EdgeInsets.symmetric(vertical: 8),
                          child: Text('= ${potions*count}', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                  ],
                ),
              ],
            ),
          ),
          if(!isCapacity&&potions>0)
            Padding(
              padding: EdgeInsetsGeometry.all(5),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12,),
                    height: kMinInteractiveDimension,
                    // alignment: Alignment.bottomCenter,
                    width:kMinInteractiveDimension,
                    decoration: BoxDecoration(
                      borderRadius: kBorderRadius15,
                      image:DecorationImage(image: AssetImage('assets/items/Stage_4_-_Potent_Concoction.webp'),fit: BoxFit.cover),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    margin: showStage?null:const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: cCard,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(potions.toString(), style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
                  ),

                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CountView extends StatelessWidget {
  const CountView({super.key, required this.count, required this.height});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      // margin: const EdgeInsets.symmetric(horizontal: 8),//showStage?null:
      decoration: BoxDecoration(
        color: Colors.black54.withAlpha(50),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          bottomLeft: Radius.circular(15),
        ),
      ),
      child: FittedBox(child: Text(count.toString(), style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 20))),
    );
  }
}


class PotionView extends StatelessWidget {
  const PotionView({
    super.key,
    required this.cardHeight,
    required this.showCounter,
    required this.potions, required this.onPotion,
  });

  final double cardHeight;
  final bool showCounter;
  final int potions;
  final VoidCallback onPotion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(horizontal: 8,vertical: 5),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            height: cardHeight,
            alignment: Alignment.bottomCenter,
            width:cardHeight,
            decoration: BoxDecoration(
              borderRadius: kBorderRadius15,
              image:DecorationImage(image: AssetImage('assets/items/Stage_4_-_Potent_Concoction_old.webp'),),
            ),
          ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              // margin: showStage?null:const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: cCard,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(potions.toString(), style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
            ),
          if(showCounter)
          Positioned(
            right:0,
            left: 0,
            top:0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onPotion ,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.remove,color: Colors.white,),
                  ),
                ),
                GestureDetector(
                  onTap: onPotion ,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add,color: Colors.white,),
                  ),
                ),
              ],
            ),
          ),


        ],
      ),
    );
  }
}

class ProgressCircle extends StatelessWidget {
  const ProgressCircle({
    super.key, required this.progress,
  });
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: kMinInteractiveDimension+8,
          width: kMinInteractiveDimension+8,
          margin: const EdgeInsets.all(8.0),
          child: CircularProgressIndicator(
            color: cCard,
            value: (progress/100).clamp(0, 100),
            backgroundColor: cBackground,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text('${(progress).clamp(0, 100).percent}%',),
        )
      ],
    );
  }
}