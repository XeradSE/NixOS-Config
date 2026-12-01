#!/usr/bin/env bash
bluetoothctl devices Connected | cut -d ' ' -f 3-
#Découpe la ligne aux espaces et garde tout à partir du 3e champ
