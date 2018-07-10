/** ****************************************************************************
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
 *  file: upCounter.v
 *
 *  upCounter
 *
 *  History:
 *  2016/05/21 Szymon Kulis    : Created
 *
 **/

module dataPathFecCounter(
  input enable,
  input clk,
  input [15:0] addValue,
  output reg [15:0] count
);
  // tmrg do_not_touch
  reg clkGate;
  wire rst=!enable;
  wire clkGated=clk&clkGate;
  wire enableVoted=enable;
  reg [16:0] countNext;
  wire [16:0] countNextVoted=countNext;

  // latch for clock gate
  always @(clk or enable)
    if(!clk)
      clkGate=enable;

  // counter register
  always @(posedge clk or posedge rst)
    if (rst)
      count <= 16'b0;
    else
      count <= countNextVoted;

  // next state logic
  always @(count or enable or addValue)
    begin
      if (!enable)
        countNext=0;
      else
        countNext=count+addValue;
      if (countNext>17'hffff)
      countNext=17'hffff;
    end

endmodule
