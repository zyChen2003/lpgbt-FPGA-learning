/* *****************************************************************************
 *  lpGBTX                                                                     *
 *  Copyright (C) 2011-2016 GBTX Team, CERN                                    *
 *                                                                             *
 *  This IP block is free for HEP experiments and other scientific research    *
 *  purposes. Commercial exploitation of a chip containing the IP is not       *
 *  permitted.  You can not redistribute the IP without written permission     *
 *  from the authors. Any modifications of the IP have to be communicated back *
 *  to the authors. The use of the IP should be acknowledged in publications,  *
 *  public presentations, user manual, and other documents.                    *
 *                                                                             *
 *  This IP is distributed in the hope that it will be useful, but WITHOUT ANY *
 *  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS  *
 *  FOR A PARTICULAR PURPOSE.                                                  *
 *                                                                             *
 *******************************************************************************
 *
 *  file: downLinkDeinterleaver.v
 *
 *  downLinkDeinterleaver
 *
 *  History:
 *  2016/05/20 Szymon Kulis    : Created
 *  2016/12/20 Szymon Kulis    : Data muxing (bert) removed
 *
 **/

module LpGBT_Model_dataPath (
    // Clocks inputs:
    input         downClki,
    input         upClki,
    input         upLinkDataPathEnable,
    input         downLinkDataPathEnable,

    // -------------------------------------------------------------------------
    // - Down link -------------------------------------------------------------
    // -------------------------------------------------------------------------
    // data input
    input  [63:0] downLinkFrame,

    // data outputs
    output [15:0] downLinkDataGroup0,
    output [15:0] downLinkDataGroup1,
    output [1:0]  downLinkDataEc,
    output [1:0]  downLinkDataIc,
    output [3:0]  downLinkHeader,
    // control signals
    input         downLinkBypassDeinterleaver,
    input         downLinkBypassFECDecoder,
    input         downLinkBypassDescsrambler,
    // -- fec counter --
    input         enableFECErrCounter,
    output [15:0] fecCorrectionCount,

    // -------------------------------------------------------------------------
    // - Up link ---------------------------------------------------------------
    // -------------------------------------------------------------------------
    // input data:
    input  [31:0] upLinkData0,
    input  [31:0] upLinkData1,
    input  [31:0] upLinkData2,
    input  [31:0] upLinkData3,
    input  [31:0] upLinkData4,
    input  [31:0] upLinkData5,
    input  [31:0] upLinkData6,
    input  [1:0]  upLinkDataIC,
    input  [1:0]  upLinkDataEC,

    // controll signals
    input         upLinkScramblerBypass,
    input         upLinkScramblerReset,
    input         upLinkFecBypass,
    input         upLinkInterleaverBypass,
    input         fecMode,
    input         txDataRate,

    // output data
    output [255:0] upLinkFrame
);

// -------------------------------------------------------------------------- //
// ------------- Triple Modular Redundancy Generator Directives ------------- //
// -------------------------------------------------------------------------- //
// tmrg default triplicate
// tmrg do_not_triplicate upLinkFrame
// tmrg do_not_triplicate downLinkFrame
// -------------------------------------------------------------------------- //

  wire upLinkClk = upClki & upLinkDataPathEnable;
  wire downLinkClk = downClki & downLinkDataPathEnable;

  wire [31:0] downLinkData;
  assign downLinkDataGroup1=downLinkData[31:16];
  assign downLinkDataGroup0=downLinkData[15:0];

  downLinkDataPath DLDP (
    .bypassDeinterleaver(downLinkBypassDeinterleaver),
    .bypassDescrambler(downLinkBypassDescsrambler),
    .bypassFECDecoder(downLinkBypassFECDecoder),
    .clk(downLinkClk),
    .dataEC(downLinkDataEc),
    .dataIC(downLinkDataIc),
    .dataOut(downLinkData),
    .downLinkFrame(downLinkFrame),
    .enableFECErrCounter(enableFECErrCounter),
    .fecCorrectionCount(fecCorrectionCount),
    .header(downLinkHeader)
  );

  wire [5:0] txDummyFec5 = 6'b001100;// TODO FIXME check the values !!
  wire [9:0] txDummyFec12= 10'b0101010101;// TODO FIXME check the values !!
  wire [111:0] upLinkDataLow, upLinkDataHigh;
  
  assign upLinkDataLow[0+:16]  = upLinkData0[0 +: 16];
  assign upLinkDataLow[16+:16] = upLinkData1[0 +: 16];
  assign upLinkDataLow[32+:16] = upLinkData2[0 +: 16];
  assign upLinkDataLow[48+:16] = upLinkData3[0 +: 16];
  assign upLinkDataLow[64+:16] = upLinkData4[0 +: 16];
  assign upLinkDataLow[80+:16] = upLinkData5[0 +: 16];
  assign upLinkDataLow[96+:16] = upLinkData6[0 +: 16];
  
  assign upLinkDataHigh[0+:16]  = upLinkData0[16+: 16];
  assign upLinkDataHigh[16+:16] = upLinkData1[16+: 16];
  assign upLinkDataHigh[32+:16] = upLinkData2[16+: 16];
  assign upLinkDataHigh[48+:16] = upLinkData3[16+: 16];
  assign upLinkDataHigh[64+:16] = upLinkData4[16+: 16];
  assign upLinkDataHigh[80+:16] = upLinkData5[16+: 16];
  assign upLinkDataHigh[96+:16] = upLinkData6[16+: 16];
      
  upLinkDataPath ULDP (
    .clk40M(upLinkClk),
    .txData0(upLinkData0),
    .txData1(upLinkData1),
    .txData2(upLinkData2),
    .txData3(upLinkData3),
    .txData4(upLinkData4),
    .txData5(upLinkData5),
    .txData6(upLinkData6),
    .txIC(upLinkDataIC),
    .txEC(upLinkDataEC),
    .txDummyFec5(6'd0),
    .txDummyFec12(10'd0),
    .scramblerBypass(upLinkScramblerBypass),
    .interleaverBypass(upLinkInterleaverBypass),
    .fecBypass(upLinkFecBypass),
    .fecMode(fecMode),
    .txDataRate(txDataRate),
    .scramblerReset(upLinkScramblerReset),
    .upLinkFrame(upLinkFrame)
  );

endmodule
