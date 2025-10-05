
//input ports
add mapped point clock clock -type PI PI
add mapped point reset reset -type PI PI
add mapped point io_mosi io_mosi -type PI PI
add mapped point io_cs io_cs -type PI PI
add mapped point io_sclk io_sclk -type PI PI
add mapped point io_monitor_in[7] io_monitor_in[7] -type PI PI
add mapped point io_monitor_in[6] io_monitor_in[6] -type PI PI
add mapped point io_monitor_in[5] io_monitor_in[5] -type PI PI
add mapped point io_monitor_in[4] io_monitor_in[4] -type PI PI
add mapped point io_monitor_in[3] io_monitor_in[3] -type PI PI
add mapped point io_monitor_in[2] io_monitor_in[2] -type PI PI
add mapped point io_monitor_in[1] io_monitor_in[1] -type PI PI
add mapped point io_monitor_in[0] io_monitor_in[0] -type PI PI

//output ports
add mapped point io_miso io_miso -type PO PO
add mapped point io_config_out[7] io_config_out[7] -type PO PO
add mapped point io_config_out[6] io_config_out[6] -type PO PO
add mapped point io_config_out[5] io_config_out[5] -type PO PO
add mapped point io_config_out[4] io_config_out[4] -type PO PO
add mapped point io_config_out[3] io_config_out[3] -type PO PO
add mapped point io_config_out[2] io_config_out[2] -type PO PO
add mapped point io_config_out[1] io_config_out[1] -type PO PO
add mapped point io_config_out[0] io_config_out[0] -type PO PO

//inout ports




//Sequential Pins
add mapped point misoPosEdgeBuffer/q misoPosEdgeBuffer_reg/Q  -type DFF DFF
add mapped point shiftingMonitor[1]/q shiftingMonitor_reg[1]/Q  -type DFF DFF
add mapped point shiftingMonitor[1]/q shiftingMonitor_reg[1]/QN  -type DFF DFF
add mapped point shiftingMonitor[2]/q shiftingMonitor_reg[2]/Q  -type DFF DFF
add mapped point shiftingMonitor[2]/q shiftingMonitor_reg[2]/QN  -type DFF DFF
add mapped point shiftingMonitor[3]/q shiftingMonitor_reg[3]/Q  -type DFF DFF
add mapped point shiftingMonitor[3]/q shiftingMonitor_reg[3]/QN  -type DFF DFF
add mapped point shiftingMonitor[4]/q shiftingMonitor_reg[4]/Q  -type DFF DFF
add mapped point shiftingMonitor[4]/q shiftingMonitor_reg[4]/QN  -type DFF DFF
add mapped point shiftingMonitor[5]/q shiftingMonitor_reg[5]/Q  -type DFF DFF
add mapped point shiftingMonitor[5]/q shiftingMonitor_reg[5]/QN  -type DFF DFF
add mapped point shiftingMonitor[6]/q shiftingMonitor_reg[6]/Q  -type DFF DFF
add mapped point shiftingMonitor[6]/q shiftingMonitor_reg[6]/QN  -type DFF DFF
add mapped point shiftingMonitor[7]/q shiftingMonitor_reg[7]/Q  -type DFF DFF
add mapped point shiftingMonitor[7]/q shiftingMonitor_reg[7]/QN  -type DFF DFF
add mapped point stateConfig[8]/q stateConfig_reg[8]/Q  -type DFF DFF
add mapped point stateConfig[7]/q stateConfig_reg[7]/Q  -type DFF DFF
add mapped point stateConfig[6]/q stateConfig_reg[6]/Q  -type DFF DFF
add mapped point stateConfig[3]/q stateConfig_reg[3]/Q  -type DFF DFF
add mapped point stateConfig[5]/q stateConfig_reg[5]/Q  -type DFF DFF
add mapped point stateConfig[4]/q stateConfig_reg[4]/Q  -type DFF DFF
add mapped point stateConfig[1]/q stateConfig_reg[1]/Q  -type DFF DFF
add mapped point stateConfig[2]/q stateConfig_reg[2]/Q  -type DFF DFF
add mapped point shiftingConfig[5]/q shiftingConfig_reg[5]/Q  -type DFF DFF
add mapped point shiftingConfig[5]/q shiftingConfig_reg[5]/QN  -type DFF DFF
add mapped point shiftingConfig[6]/q shiftingConfig_reg[6]/Q  -type DFF DFF
add mapped point shiftingConfig[6]/q shiftingConfig_reg[6]/QN  -type DFF DFF
add mapped point shiftingConfig[4]/q shiftingConfig_reg[4]/Q  -type DFF DFF
add mapped point shiftingConfig[4]/q shiftingConfig_reg[4]/QN  -type DFF DFF
add mapped point shiftingConfig[8]/q shiftingConfig_reg[8]/Q  -type DFF DFF
add mapped point shiftingConfig[8]/q shiftingConfig_reg[8]/QN  -type DFF DFF
add mapped point shiftingConfig[0]/q shiftingConfig_reg[0]/Q  -type DFF DFF
add mapped point shiftingConfig[0]/q shiftingConfig_reg[0]/QN  -type DFF DFF
add mapped point shiftingConfig[3]/q shiftingConfig_reg[3]/Q  -type DFF DFF
add mapped point shiftingConfig[3]/q shiftingConfig_reg[3]/QN  -type DFF DFF
add mapped point shiftingConfig[1]/q shiftingConfig_reg[1]/Q  -type DFF DFF
add mapped point shiftingConfig[1]/q shiftingConfig_reg[1]/QN  -type DFF DFF
add mapped point shiftingConfig[7]/q shiftingConfig_reg[7]/Q  -type DFF DFF
add mapped point shiftingConfig[7]/q shiftingConfig_reg[7]/QN  -type DFF DFF
add mapped point shiftingConfig[2]/q shiftingConfig_reg[2]/Q  -type DFF DFF
add mapped point shiftingConfig[2]/q shiftingConfig_reg[2]/QN  -type DFF DFF
add mapped point async_set_register/_Q[0]/q async_set_register__Q_reg[0]/Q  -type DFF DFF
add mapped point async_set_register/_Q[0]/q async_set_register__Q_reg[0]/QN  -type DFF DFF
add mapped point _T_43/q _T_43_reg/Q  -type DFF DFF
add mapped point _T_43/q _T_43_reg/QN  -type DFF DFF



//Black Boxes



//Empty Modules as Blackboxes
