with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with Ada.Numerics.Elementary_Functions;

package body Day6_2026 is

   --     --- Day 6: Obscured Airfield ---
   --  Visibility from the storms is so bad that you don't even notice the towering control tower until you're almost right next to it. Although there haven't been any planes in or out recently, an entire delivery of pixie dust is still here from one of the last planes that made it in. Since it's not a very safe substance to handle, the Elves shoo you away while they transfer it to the train.
   --
   --  Because no planes are flying, the airfield staff are taking this opportunity to install a completely new airfield lighting system. The lighting system is a large, square grid of lights; each light is connected to the orthogonally (not diagonally) adjacent lights by wires.
   --
   --  There's just one problem: the lighting system is currently all tangled up, and the Elves are having trouble untangling it. Fortunately, it comes with an instruction manual (your puzzle input) which describes which lights are connected to which other lights.
   --
   --  For example, suppose you had the following instruction manual:
   --
   --  7-8
   --  6-9,8
   --  1-4,6
   --  5-7,6,2
   --  9-2,4
   --  3-1
   --  8-3
   --  Each line of text contains the ID of a light, a dash, and then a comma-separated list of other light IDs that the first light is connected to. So, the line 7-8 means "light 7 is connected to light 8", while the line 5-7,6,2 means "light 5 is connected to light 7, light 6, and light 2" (but says nothing about whether lights 7, 6, or 2 are connected with each other). Connections aren't directional; 1-2 means the same thing as 2-1.
   --
   --  Visually, the above example unfolds into the following shape:
   --
   --  4--9--2
   --  |  |  |
   --  1--6--5
   --  |  |  |
   --  3--8--7
   --  To begin, the Elves would like to know the ID of the light which is exactly in the middle of the grid. In the above example, the ID of the light in the middle of the grid is 6.
   --
   --  Analyze the wire connections described in the instruction manual. What is the ID of the light which is exactly in the middle of the grid?

   --     --- Part Two ---
   --  Based on your analysis, the Elves start to untangle the giant grid of lights and wires. Directly connected lights are all the same distance apart, and the wires neatly form squares with lights at the corners. However, they quickly realize a new problem: they don't know the correct orientation for the grid!
   --
   --  Fortunately, the lighting system also comes with a method that can be used to set up the grid in exactly the correct orientation by putting the lights with IDs 1, 2, and 3 at specific coordinates:
   --
   --  The light with ID 1 goes at coordinates 47,30.
   --  The light with ID 2 goes at coordinates 29,59.
   --  The light with ID 3 goes at coordinates 56,35.
   --  After flipping and rotating the grid appropriately to line up those lights at the necessary positions, the lighting system is correctly oriented.
   --
   --  In the above example, if you were to instead place the light with ID 1 at 11,20, place the light with ID 2 at 10,22, and place the light with ID 3 at 12,20, then the light with ID 7 would end up at coordinates 12,22. (This example uses much smaller coordinates for light IDs 1, 2, and 3 because it unfolds into a much smaller shape than your actual input. Your actual input should use the three coordinates in the list above.)
   --
   --  Once the lighting system is correctly positioned, what are the coordinates of the light with ID 2026?

   type Node_Type_Type is (Interior, Edge, Corner, Invalid);

   subtype Node_Index_Type is Integer range 0 .. 9999;
   subtype Connection_Index_Type is Integer range 0 .. 4;

   type Connections_Type is array (Connection_Index_Type range 1 .. Connection_Index_Type'Last) of Node_Index_Type;

   type Coordinates_Type is array (1 .. 2) of Integer;

   Special_Nodes : array (1 .. 4) of Coordinates_Type := (others => (-1, -1));

   type Node_Type is
      record
         Node_Id           : Node_Index_Type := 0;
         Node_Type         : Node_Type_Type  := Invalid;
         Connections_Count : Connection_Index_Type := 0;
         Connections       : Connections_Type := (others => 0);
         Used              : Boolean := False;
         Coordinates       : Coordinates_Type := (-1, -1);
      end record;

   type Nodes_Type is array (Node_Index_Type range 1 .. Node_Index_Type'Last) of Node_Type;

   Nodes : Nodes_Type;
   --  edges : nodes_type;
   --  corners : nodes_type;

   Node_Count : Integer := 0;
   Corner_Count : Integer := 0;
   Edge_Count : Integer := 0;

   procedure Get_Input (S : Ada.Text_IO.File_Type)
   is

      USV : Ada.Strings.Unbounded.Unbounded_String;

      Current_Digit : String (1 .. 4);

      Digit_Count : Integer;

      Node_Id            : Node_Index_Type;
      Connection_Node_Id : Node_Index_Type;

      Connection_Exists : Boolean;

      procedure Save_Current_Connection is
      begin
         --  set up the connection from this node to the connection node
         Connection_Node_Id := Connection_Index_Type'Value (Current_Digit);

         Connection_Exists := False;
         for X in 1 .. Nodes (Node_Id).Connections_Count
         loop
            if Nodes (Node_Id).Connections (X) = Connection_Node_Id
            then
               Connection_Exists := True;
            end if;
         end loop;

         if not Connection_Exists
         then
            Nodes (Node_Id).Connections_Count := @ + 1;
            Nodes (Node_Id).Connections (Nodes (Node_Id).Connections_Count) := Connection_Node_Id;
         end if;

         --  ensure we have a connection in the other direction for completeness
         Nodes (Connection_Node_Id).Node_Id := Connection_Node_Id;

         Connection_Exists := False;
         for X in 1 .. Nodes (Connection_Node_Id).Connections_Count
         loop
            if Nodes (Connection_Node_Id).Connections (X) = Node_Id
            then
               Connection_Exists := True;
            end if;
         end loop;

         if not Connection_Exists
         then
            Nodes (Connection_Node_Id).Connections_Count := @ + 1;
            Nodes (Connection_Node_Id).Connections (Nodes (Connection_Node_Id).Connections_Count) := Node_Id;
         end if;

         Current_Digit := "    ";
         Digit_Count := 1;

      end Save_Current_Connection;

   begin

      while not Ada.Text_IO.End_Of_File (S) loop

         USV := Ada.Strings.Unbounded.Text_IO.Get_Line (S);

         declare
            Current_String : constant String := Ada.Strings.Unbounded.To_String (USV);
         begin
            Digit_Count := 1;
            Current_Digit := "    ";

            for X in 1 .. Current_String'Length
            loop
               if Current_String (X) in '0' .. '9'
               then
                  Current_Digit (Digit_Count) := Current_String (X);
                  Digit_Count := @ + 1;

                  if X = Current_String'Length
                  then
                     Save_Current_Connection;
                  end if;
               elsif Current_String (X) = '-'
               then
                  Node_Id := Node_Index_Type'Value (Current_Digit);
                  Current_Digit := "    ";
                  Digit_Count := 1;

                  Nodes (Node_Id).Node_Id := Node_Id;

               elsif Current_String (X) = ','
               then
                  Save_Current_Connection;
               end if;
            end loop;
         end;

      end loop;

   end Get_Input;

   procedure Run is

      Input_File   : Ada.Text_IO.File_Type;

   begin
      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day6_2026.txt");

      Get_Input (Input_File);

      for X in Nodes'Range
      loop
         if Nodes (X).Connections_Count in 0 .. 1
         then
            Nodes (X).Node_Type := Invalid;
         elsif Nodes (X).Connections_Count = 2
         then
            Nodes (X).Node_Type := Corner;
            Corner_Count := @ + 1;
            Node_Count := @ + 1;
         elsif Nodes (X).Connections_Count = 3
         then
            Nodes (X).Node_Type := Edge;
            Edge_Count := @ + 1;
            Node_Count := @ + 1;
         elsif Nodes (X).Connections_Count = 4
         then
            Nodes (X).Node_Type := Interior;
            Node_Count := @ + 1;
         end if;
      end loop;

      declare
         Square_Size : constant Integer := Integer (Ada.Numerics.Elementary_Functions.Sqrt (Float (Node_Count)));
         Edges       : array (1 .. Edge_Count + 4) of Node_Type;

         Side : constant Integer := Square_Size;

         Square_Nodes         : array (1 .. Side, 1 .. Side) of Node_Type;
         Square_Nodes_Aligned : array (1 .. Side, 1 .. Side) of Node_Type;

         First_Corner         : Boolean := True;

         First_Corner_Node    : Integer;

         Edge_Found           : Boolean;

         A_First              : Boolean;
         B_First              : Boolean;

         procedure Set_Special_Node (X : in Integer;
                                     Y : in Integer)
         is
         begin
            if Square_Nodes (Y, X).Node_Id = 1
            then
               Special_Nodes (1) := (Y, X);
            elsif Square_Nodes (Y, X).Node_Id = 2
            then
               Special_Nodes (2) := (Y, X);
            elsif Square_Nodes (Y, X).Node_Id = 3
            then
               Special_Nodes (3) := (Y, X);
            elsif Square_Nodes (Y, X).Node_Id = 2026
            then
               Special_Nodes (4) := (Y, X);
            end if;
         end Set_Special_Node;

      begin

         Edge_Count := @ + Corner_Count;

         for X in Nodes'Range
         loop
            if Nodes (X).Node_Type = Edge or else Nodes (X).Node_Type = Corner
            then
               Edges (Edge_Count) := Nodes (X);
               if Edges (Edge_Count).Node_Type = Corner and then First_Corner
               then
                  Edges (Edge_Count).Used := True;
                  First_Corner_Node := Edge_Count;
                  First_Corner := False;
               end if;
               Edge_Count := @ - 1;
            end if;
         end loop;

         Square_Nodes (1, 1) := Edges (First_Corner_Node);
         Square_Nodes (1, 1).Coordinates := (1, 1);
         for X in Square_Nodes'Range (2)
         loop
            for Y in Square_Nodes'Range (1)
            loop
               if (X = 1 and then Y = 1)
               then
                  Set_Special_Node (X, Y);
               elsif (Y /= 1 and then
                        (X = 1 or else X = Square_Nodes'Last (2)))
               then
                  Edge_Found := False;
                  for Z in Edges'Range
                  loop
                     if (Edges (Z).Connections (1) = Square_Nodes (Y - 1, X).Node_Id or else
                         Edges (Z).Connections (2) = Square_Nodes (Y - 1, X).Node_Id or else
                         Edges (Z).Connections (3) = Square_Nodes (Y - 1, X).Node_Id)
                       and then
                         not Edges (Z).Used
                     then
                        Square_Nodes (Y, X) := Edges (Z);
                        Edges (Z).Used := True;
                        Edge_Found := True;
                        exit;
                     end if;
                  end loop;
                  if Edge_Found
                  then
                     Set_Special_Node (X, Y);
                  end if;
               elsif (X /= 1 and then
                        (Y = 1 or else Y = Square_Nodes'Last (1)))
               then
                  Edge_Found := False;
                  for Z in Edges'Range
                  loop
                     if (Edges (Z).Connections (1) = Square_Nodes (Y, X - 1).Node_Id or Else
                         Edges (Z).Connections (2) = Square_Nodes (Y, X - 1).Node_Id or else
                         Edges (Z).Connections (3) = Square_Nodes (Y, X - 1).Node_Id)
                       and then
                       not Edges (Z).Used
                     then
                        Square_Nodes (Y, X) := Edges (Z);
                        Edges (Z).Used := True;
                        Edge_Found := True;
                        exit;
                     end if;
                  end loop;
                  if Edge_Found
                  then
                     Square_Nodes (Y, X).Coordinates := (Y, X);
                     Set_Special_Node (X, Y);
                  end if;
               else
                  Node_Scan :
                  for Z in Nodes'Range
                  loop
                     if Nodes (Z).Node_Type = Interior
                     then
                        for A in 1 .. Nodes (Z).Connections_Count
                        loop
                           if Square_Nodes (Y, X - 1).Node_Id = Nodes (Z).Connections (A)
                             and then
                               not Nodes (Z).Used
                           then
                              Square_Nodes (Y, X) := Nodes (Z);
                              Square_Nodes (Y, X).Coordinates := (Y, X);
                              Nodes (Z).Used := True;

                              Set_Special_Node (X, Y);
                              exit Node_Scan;
                           end if;
                        end loop;
                     end if;
                  end loop Node_Scan;
               end if;

            end loop;
         end loop;

         Ada.Text_Io.Put_Line ("centre Part I " & Square_Nodes (Square_Size / 2 + 1, Square_Size / 2 + 1).Node_Id'Img);
         Ada.Text_Io.Put_Line ("Square_Size " & Square_Size'Img);

         --  The light with ID 1 goes at coordinates 47,30.
         --  The light with ID 2 goes at coordinates 29,59.
         --  The light with ID 3 goes at coordinates 56,35.

         Ada.Text_Io.Put_Line ("ID 1 " & Special_Nodes (1) (1)'Img & " " & Special_Nodes (1) (2)'Img);
         Ada.Text_Io.Put_Line ("ID 2 " & Special_Nodes (2) (1)'Img & " " & Special_Nodes (2) (2)'Img);
         Ada.Text_Io.Put_Line ("ID 3 " & Special_Nodes (3) (1)'Img & " " & Special_Nodes (3) (2)'Img);
         Ada.Text_Io.Put_Line ("ID 2026 " & Special_Nodes (4) (1)'Img & " " & Special_Nodes (4) (2)'Img);

         --  work out the rotation
         A_First := Special_Nodes (2) (1) - Special_Nodes (1) (1) + 47 = 29;
         B_First := Special_Nodes (2) (2) - Special_Nodes (1) (2) + 30 = 59;

         for A in Square_Nodes'Range (1)
         loop
            for B in Square_Nodes'Range (2)
            loop
               Square_Nodes_Aligned (A, B) := Square_Nodes (A, B);
               if (A_First)
               then
                  Square_Nodes_Aligned (A, B).Coordinates (1) := (A - 28 + 47);
               else
                  Square_Nodes_Aligned (A, B).Coordinates (1) := (28 - A + 47);
               end if;
               if (B_First)
               then
                  Square_Nodes_Aligned (A, B).Coordinates (2) := (B - 37 + 30);
               else
                  Square_Nodes_Aligned (A, B).Coordinates (2) := (37 - B + 30);
               end if;
            end loop;
         end loop;

         Ada.Text_Io.Put_Line ("ID 1 " & Square_Nodes_Aligned (Special_Nodes (1) (1), Special_Nodes (1) (2)).Coordinates (1)'Img &
                                 " " & Square_Nodes_Aligned (Special_Nodes (1) (1), Special_Nodes (1) (2)).Coordinates (2)'Img);
         Ada.Text_Io.Put_Line ("ID 2 " & Square_Nodes_Aligned (Special_Nodes (2) (1), Special_Nodes (2) (2)).Coordinates (1)'Img &
                                 " " & Square_Nodes_Aligned (Special_Nodes (2) (1), Special_Nodes (2) (2)).Coordinates (2)'Img);
         Ada.Text_Io.Put_Line ("ID 3 " & Square_Nodes_Aligned (Special_Nodes (3) (1), Special_Nodes (3) (2)).Coordinates (1)'Img &
                                 " " & Square_Nodes_Aligned (Special_Nodes (3) (1), Special_Nodes (3) (2)).Coordinates (2)'Img);
         Ada.Text_Io.Put_Line ("ID 2026 " & Square_Nodes_Aligned (Special_Nodes (4) (1), Special_Nodes (4) (2)).Coordinates (1)'Img &
                                 " " & Square_Nodes_Aligned (Special_Nodes (4) (2), Special_Nodes (4) (2)).Coordinates (2)'Img);
      end;

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day6_2026;
