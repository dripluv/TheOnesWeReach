{
  "$GMRoomUI": "",
  "%Name": "RoomUI",
  "children": [
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_TIMER",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "TimerDisplay",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000001",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000001",
              "objectId": {
                "name": "obj_ui_timer_display",
                "path": "objects/obj_ui_timer_display/obj_ui_timer_display.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 56.0
          },
          "justifyContent": 1,
          "name": "TimerDisplay",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1170.0
          },
          "positionTop": {
            "unit": 1,
            "value": 20.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 176.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_TIMER",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_DEBUG",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "DebugText",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000002",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000002",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "debug"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 142.0
          },
          "justifyContent": 1,
          "name": "DebugText",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 202.0
          },
          "positionTop": {
            "unit": 1,
            "value": 28.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 500.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DebugPanel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000003",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000003",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "debug_panel"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 166.0
          },
          "justifyContent": 1,
          "name": "DebugPanel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 188.0
          },
          "positionTop": {
            "unit": 1,
            "value": 18.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 528.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_DEBUG",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_SETTINGS",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "PopupTimer",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000004",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000004",
              "objectId": {
                "name": "obj_ui_timer_display",
                "path": "objects/obj_ui_timer_display/obj_ui_timer_display.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 56.0
          },
          "justifyContent": 1,
          "name": "PopupTimer",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1170.0
          },
          "positionTop": {
            "unit": 1,
            "value": 20.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 176.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "SettingsTitle",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000005",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000005",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_title"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 40.0
          },
          "justifyContent": 1,
          "name": "SettingsTitle",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 440.0
          },
          "positionTop": {
            "unit": 1,
            "value": 154.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 487.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "BgmLabel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000006",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000006",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_bgm"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 42.0
          },
          "justifyContent": 1,
          "name": "BgmLabel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 450.0
          },
          "positionTop": {
            "unit": 1,
            "value": 205.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 140.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "BgmSlider",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000007",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000007",
              "objectId": {
                "name": "obj_ui_slider",
                "path": "objects/obj_ui_slider/obj_ui_slider.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_slider",
                    "path": "objects/obj_ui_slider/obj_ui_slider.yy"
                  },
                  "propertyId": {
                    "name": "setting_id",
                    "path": "objects/obj_ui_slider/obj_ui_slider.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "bgm"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 42.0
          },
          "justifyContent": 1,
          "name": "BgmSlider",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 600.0
          },
          "positionTop": {
            "unit": 1,
            "value": 208.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 317.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "SfxLabel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000008",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000008",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_sfx"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 42.0
          },
          "justifyContent": 1,
          "name": "SfxLabel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 450.0
          },
          "positionTop": {
            "unit": 1,
            "value": 273.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 140.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "SfxSlider",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000009",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000009",
              "objectId": {
                "name": "obj_ui_slider",
                "path": "objects/obj_ui_slider/obj_ui_slider.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_slider",
                    "path": "objects/obj_ui_slider/obj_ui_slider.yy"
                  },
                  "propertyId": {
                    "name": "setting_id",
                    "path": "objects/obj_ui_slider/obj_ui_slider.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "sfx"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 42.0
          },
          "justifyContent": 1,
          "name": "SfxSlider",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 600.0
          },
          "positionTop": {
            "unit": 1,
            "value": 276.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 317.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "WindowButton",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000A",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000A",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_window"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 48.0
          },
          "justifyContent": 1,
          "name": "WindowButton",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 450.0
          },
          "positionTop": {
            "unit": 1,
            "value": 350.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 467.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "ExitButton",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000B",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000B",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_exit"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Exit Game"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 48.0
          },
          "justifyContent": 1,
          "name": "ExitButton",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 450.0
          },
          "positionTop": {
            "unit": 1,
            "value": 420.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 467.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "CloseButton",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000C",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000C",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_close"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Close  [Esc]"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 48.0
          },
          "justifyContent": 1,
          "name": "CloseButton",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 450.0
          },
          "positionTop": {
            "unit": 1,
            "value": 492.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 467.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "SettingsPanel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000D",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000D",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_panel"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 445.0
          },
          "justifyContent": 1,
          "name": "SettingsPanel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 410.0
          },
          "positionTop": {
            "unit": 1,
            "value": 135.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 547.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "SettingsDim",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000E",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000E",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dim"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 2,
            "value": 100.0
          },
          "justifyContent": 1,
          "name": "SettingsDim",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 0.0
          },
          "positionTop": {
            "unit": 1,
            "value": 0.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 2,
            "value": 100.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_SETTINGS",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_DIALOGUE",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "PopupTimer",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000000F",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000000F",
              "objectId": {
                "name": "obj_ui_timer_display",
                "path": "objects/obj_ui_timer_display/obj_ui_timer_display.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 56.0
          },
          "justifyContent": 1,
          "name": "PopupTimer",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1170.0
          },
          "positionTop": {
            "unit": 1,
            "value": 20.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 176.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialoguePortrait",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000010",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000010",
              "objectId": {
                "name": "obj_ui_portrait",
                "path": "objects/obj_ui_portrait/obj_ui_portrait.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 310.0
          },
          "justifyContent": 1,
          "name": "DialoguePortrait",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 92.0
          },
          "positionTop": {
            "unit": 1,
            "value": 407.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 230.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueSpeaker",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000011",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000011",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_speaker"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 44.0
          },
          "justifyContent": 1,
          "name": "DialogueSpeaker",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 401.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueText",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000012",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000012",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_text"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 213.0
          },
          "justifyContent": 1,
          "name": "DialogueText",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 460.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueChoice0",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000013",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000013",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_choice"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "item_index",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "0"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 68.0
          },
          "justifyContent": 1,
          "name": "DialogueChoice0",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 460.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueChoice1",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000014",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000014",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_choice"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "item_index",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "1"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 68.0
          },
          "justifyContent": 1,
          "name": "DialogueChoice1",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 536.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueChoice2",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000015",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000015",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_choice"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "item_index",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "2"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 68.0
          },
          "justifyContent": 1,
          "name": "DialogueChoice2",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 612.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueContinue",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000016",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000016",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_continue"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "DialogueContinue",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 986.0
          },
          "positionTop": {
            "unit": 1,
            "value": 676.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 197.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueExpiry",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000017",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000017",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_expiry"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 24.0
          },
          "justifyContent": 1,
          "name": "DialogueExpiry",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 348.0
          },
          "positionTop": {
            "unit": 1,
            "value": 713.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 835.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialoguePanel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000018",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000018",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dialogue_panel"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 376.0
          },
          "justifyContent": 1,
          "name": "DialoguePanel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 70.0
          },
          "positionTop": {
            "unit": 1,
            "value": 372.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 1226.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "DialogueDim",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000019",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000019",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "dim"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 2,
            "value": 100.0
          },
          "justifyContent": 1,
          "name": "DialogueDim",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 0.0
          },
          "positionTop": {
            "unit": 1,
            "value": 0.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 2,
            "value": 100.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_DIALOGUE",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_INVENTORY",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "InventoryTitle",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001A",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001A",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "inventory_title"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 24.0
          },
          "justifyContent": 1,
          "name": "InventoryTitle",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 838.0
          },
          "positionTop": {
            "unit": 1,
            "value": 608.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 164.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventoryPrev",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001B",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001B",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "inventory_prev"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "<"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "InventoryPrev",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 832.0
          },
          "positionTop": {
            "unit": 1,
            "value": 636.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 40.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventorySlot0",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001C",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001C",
              "objectId": {
                "name": "obj_ui_item_slot",
                "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_item_slot",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "propertyId": {
                    "name": "slot_index",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "0"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "InventorySlot0",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 880.0
          },
          "positionTop": {
            "unit": 1,
            "value": 636.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 134.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventorySlot1",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001D",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001D",
              "objectId": {
                "name": "obj_ui_item_slot",
                "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_item_slot",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "propertyId": {
                    "name": "slot_index",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "1"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "InventorySlot1",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1022.0
          },
          "positionTop": {
            "unit": 1,
            "value": 636.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 134.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventorySlot2",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001E",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001E",
              "objectId": {
                "name": "obj_ui_item_slot",
                "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_item_slot",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "propertyId": {
                    "name": "slot_index",
                    "path": "objects/obj_ui_item_slot/obj_ui_item_slot.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "2"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "InventorySlot2",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1164.0
          },
          "positionTop": {
            "unit": 1,
            "value": 636.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 134.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventoryNext",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI0000001F",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI0000001F",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "inventory_next"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ">"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "InventoryNext",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1306.0
          },
          "positionTop": {
            "unit": 1,
            "value": 636.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 32.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "InventoryPanel",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000020",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000020",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "inventory_panel"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 104.0
          },
          "justifyContent": 1,
          "name": "InventoryPanel",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 820.0
          },
          "positionTop": {
            "unit": 1,
            "value": 598.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 526.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_INVENTORY",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_HUD",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "SettingsButton",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000021",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000021",
              "objectId": {
                "name": "obj_ui_icon_button",
                "path": "objects/obj_ui_icon_button/obj_ui_icon_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_icon_button",
                    "path": "objects/obj_ui_icon_button/obj_ui_icon_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_icon_button/obj_ui_icon_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "settings_open"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_icon_button",
                    "path": "objects/obj_ui_icon_button/obj_ui_icon_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_icon_button/obj_ui_icon_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 48.0
          },
          "justifyContent": 1,
          "name": "SettingsButton",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 20.0
          },
          "positionTop": {
            "unit": 1,
            "value": 20.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 48.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "StressFace",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000022",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000022",
              "objectId": {
                "name": "obj_ui_face",
                "path": "objects/obj_ui_face/obj_ui_face.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 64.0
          },
          "justifyContent": 1,
          "name": "StressFace",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 20.0
          },
          "positionTop": {
            "unit": 1,
            "value": 674.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 64.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "StressBar",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000023",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000023",
              "objectId": {
                "name": "obj_ui_stress_bar",
                "path": "objects/obj_ui_stress_bar/obj_ui_stress_bar.yy"
              },
              "properties": [],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 88.0
          },
          "justifyContent": 1,
          "name": "StressBar",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 96.0
          },
          "positionTop": {
            "unit": 1,
            "value": 660.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 260.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "CurrentItem",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI00000024",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI00000024",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "inventory_toggle"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 54.0
          },
          "justifyContent": 1,
          "name": "CurrentItem",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 1126.0
          },
          "positionTop": {
            "unit": 1,
            "value": 694.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 220.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_HUD",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": true
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_TITLE",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "TitleHeading",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_TitleHeading",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_TitleHeading",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "title_heading"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 76.0
          },
          "justifyContent": 1,
          "name": "TitleHeading",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 323.0
          },
          "positionTop": {
            "unit": 1,
            "value": 176.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 720.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "TitleSubtitle",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_TitleSubtitle",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_TitleSubtitle",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "title_subtitle"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 42.0
          },
          "justifyContent": 1,
          "name": "TitleSubtitle",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 423.0
          },
          "positionTop": {
            "unit": 1,
            "value": 268.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 520.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "TitleStart",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_TitleStart",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_TitleStart",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "title_start"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Start"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 62.0
          },
          "justifyContent": 1,
          "name": "TitleStart",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 523.0
          },
          "positionTop": {
            "unit": 1,
            "value": 390.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 320.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "TitleExit",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_TitleExit",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_TitleExit",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "title_exit"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Exit"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 62.0
          },
          "justifyContent": 1,
          "name": "TitleExit",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 523.0
          },
          "positionTop": {
            "unit": 1,
            "value": 474.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 320.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "UI_TITLEBackdrop",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI_TITLEBackdrop",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI_TITLEBackdrop",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "title_backdrop"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 768.0
          },
          "justifyContent": 1,
          "name": "UI_TITLEBackdrop",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 0.0
          },
          "positionTop": {
            "unit": 1,
            "value": 0.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 1366.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_TITLE",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    },
    {
      "$GMRUILayer": "v1",
      "%Name": "UI_ENDING",
      "alignItems": 2,
      "children": [
        {
          "$GMRFlexPanel": "",
          "%Name": "EndingHeading",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_EndingHeading",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_EndingHeading",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "ending_heading"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 66.0
          },
          "justifyContent": 1,
          "name": "EndingHeading",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 383.0
          },
          "positionTop": {
            "unit": 1,
            "value": 185.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 600.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "EndingSummary",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_EndingSummary",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_EndingSummary",
              "objectId": {
                "name": "obj_ui_label",
                "path": "objects/obj_ui_label/obj_ui_label.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "ending_summary"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_label/obj_ui_label.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": ""
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 155.0
          },
          "justifyContent": 1,
          "name": "EndingSummary",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 423.0
          },
          "positionTop": {
            "unit": 1,
            "value": 280.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 520.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "EndingRestart",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_EndingRestart",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_EndingRestart",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "ending_restart"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Restart"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 62.0
          },
          "justifyContent": 1,
          "name": "EndingRestart",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 423.0
          },
          "positionTop": {
            "unit": 1,
            "value": 500.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 230.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "EndingTitle",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_EndingTitle",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_EndingTitle",
              "objectId": {
                "name": "obj_ui_button",
                "path": "objects/obj_ui_button/obj_ui_button.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "action_id",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "ending_title"
                },
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_button",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "propertyId": {
                    "name": "label",
                    "path": "objects/obj_ui_button/obj_ui_button.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "Return to Title"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 62.0
          },
          "justifyContent": 1,
          "name": "EndingTitle",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 713.0
          },
          "positionTop": {
            "unit": 1,
            "value": 500.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 230.0
          }
        },
        {
          "$GMRFlexPanel": "",
          "%Name": "UI_ENDINGBackdrop",
          "alignItems": 2,
          "children": [
            {
              "$GMRInstance": "v4",
              "%Name": "inst_UI_ENDINGBackdrop",
              "colour": 4294967295,
              "flexProperties": {
                "$InstanceFlexProps": "v1",
                "anchor": 4,
                "resourceType": "InstanceFlexProps",
                "stretchHeight": true,
                "stretchWidth": true
              },
              "frozen": false,
              "hasCreationCode": false,
              "ignore": false,
              "imageIndex": 0,
              "imageSpeed": 1.0,
              "inheritCode": false,
              "inheritedItemId": null,
              "inheritItemSettings": false,
              "isDnd": false,
              "name": "inst_UI_ENDINGBackdrop",
              "objectId": {
                "name": "obj_ui_panel",
                "path": "objects/obj_ui_panel/obj_ui_panel.yy"
              },
              "properties": [
                {
                  "$GMOverriddenProperty": "v1",
                  "%Name": "",
                  "name": "",
                  "objectId": {
                    "name": "obj_ui_panel",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "propertyId": {
                    "name": "role",
                    "path": "objects/obj_ui_panel/obj_ui_panel.yy"
                  },
                  "resourceType": "GMOverriddenProperty",
                  "resourceVersion": "2.0",
                  "value": "ending_backdrop"
                }
              ],
              "resourceType": "GMRInstance",
              "resourceVersion": "2.0",
              "rotation": 0.0,
              "scaleX": 1.0,
              "scaleY": 1.0,
              "x": 0.0,
              "y": 0.0
            }
          ],
          "flexDirection": 0,
          "height": {
            "unit": 1,
            "value": 768.0
          },
          "justifyContent": 1,
          "name": "UI_ENDINGBackdrop",
          "nodeColour": 4282970745,
          "positionLeft": {
            "unit": 1,
            "value": 0.0
          },
          "positionTop": {
            "unit": 1,
            "value": 0.0
          },
          "positionType": 2,
          "resourceType": "GMRFlexPanel",
          "resourceVersion": "2.0",
          "width": {
            "unit": 1,
            "value": 1366.0
          }
        }
      ],
      "flexDirection": 0,
      "gridX": 8,
      "gridY": 8,
      "justifyContent": 1,
      "name": "UI_ENDING",
      "nodeColour": 4294068297,
      "resourceType": "GMRUILayer",
      "resourceVersion": "2.0",
      "visible": false
    }
  ],
  "locked": false,
  "name": "RoomUI",
  "parent": {
    "name": "The Ones We Reach",
    "path": "The Ones We Reach.yyp"
  },
  "resourceType": "GMRoomUI",
  "resourceVersion": "2.0",
  "viewspaceChildren": [],
  "visible": true
}
