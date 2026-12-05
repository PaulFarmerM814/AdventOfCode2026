with Ada.Strings.Unbounded; use type Ada.Strings.Unbounded.Unbounded_String;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

package body Day2_2026 is


   Wpt_Distance_Red : constant array (Character) of Integer := ('r'    => 6,
                                                                'o'    => 1,
                                                                'y'    => 2,
                                                                'g'    => 3,
                                                                'b'    => 4,
                                                                'v'    => 5,
                                                                others => 0);

   Wpt_Distance_Orange : constant array (Character) of Integer := ('r'    => 5,
                                                                   'o'    => 6,
                                                                   'y'    => 1,
                                                                   'g'    => 2,
                                                                   'b'    => 3,
                                                                   'v'    => 4,
                                                                   others => 0);

   Wpt_Distance_Yellow : constant array (Character) of Integer := ('r'    => 4,
                                                                   'o'    => 5,
                                                                   'y'    => 6,
                                                                   'g'    => 1,
                                                                   'b'    => 2,
                                                                   'v'    => 3,
                                                                   others => 0);

   Wpt_Distance_Green : constant array (Character) of Integer := ('r'    => 3,
                                                                  'o'    => 4,
                                                                  'y'    => 5,
                                                                  'g'    => 6,
                                                                  'b'    => 1,
                                                                  'v'    => 2,
                                                                  others => 0);

   Wpt_Distance_Blue : constant array (Character) of Integer := ('r'    => 2,
                                                                 'o'    => 3,
                                                                 'y'    => 4,
                                                                 'g'    => 5,
                                                                 'b'    => 6,
                                                                 'v'    => 1,
                                                                 others => 0);

   Wpt_Distance_Violet : constant array (Character) of Integer := ('r'    => 1,
                                                                   'o'    => 2,
                                                                   'y'    => 3,
                                                                   'g'    => 4,
                                                                   'b'    => 5,
                                                                   'v'    => 6,
                                                                   others => 0);

   R_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   O_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   Y_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   G_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   B_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   V_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;


   function Get_Input (S : in Ada.Text_IO.File_Type) return String
   is

      USV : constant Ada.Strings.Unbounded.Unbounded_String :=
              Ada.Strings.Unbounded.Text_IO.Get_Line (S);

      SV : constant String := Ada.Strings.Unbounded.To_String (USV);

   begin

      return SV;

   end Get_Input;

   procedure Run is

      Input_File   : Ada.Text_IO.File_Type;

      Distance           : Integer := 0;
      Reordered_Distance : Integer := 0;

      Reordered_String   : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;

   begin

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day2_2026.txt");

      declare
         Input_String        : constant String := Get_Input (Input_File);
         Current_Pos         : Integer := Input_String'First;
         Last_Input          : Character := 'r';
         Current_Instruction : Character;

      begin

         while Current_Pos <= Input_String'Last
         loop

            Current_Instruction := Input_String (Current_Pos);

            case Current_Instruction is
               when 'r' =>
                  Ada.Strings.Unbounded.Append (R_String, "r");
               when 'o' =>
                  Ada.Strings.Unbounded.Append (O_String, "o");
               when 'y' =>
                  Ada.Strings.Unbounded.Append (Y_String, "y");
               when 'g' =>
                  Ada.Strings.Unbounded.Append (G_String, "g");
               when 'b' =>
                  Ada.Strings.Unbounded.Append (B_String, "b");
               when 'v' =>
                  Ada.Strings.Unbounded.Append (V_String, "v");
               when others =>
                  null;
            end case;

            case Last_Input is
               when 'r' =>
                  Distance := @ + Wpt_Distance_Red (Current_Instruction);
               when 'o' =>
                  Distance := @ + Wpt_Distance_Orange (Current_Instruction);
               when 'y' =>
                  Distance := @ + Wpt_Distance_Yellow (Current_Instruction);
               when 'g' =>
                  Distance := @ + Wpt_Distance_Green (Current_Instruction);
               when 'b' =>
                  Distance := @ + Wpt_Distance_Blue (Current_Instruction);
               when 'v' =>
                  Distance := @ + Wpt_Distance_Violet (Current_Instruction);
               when others =>
                  null;
            end case;

            Current_Pos := @ + 1;

            Last_Input := Current_Instruction;
         end loop;

      end;

      Reordered_String := R_String & V_String & B_String & G_String & Y_String & O_String;

      declare
         Input_String        : constant String := Ada.Strings.Unbounded.To_String (Reordered_String);
         Current_Pos         : Integer := Input_String'First;
         Last_Input          : Character := 'r';
         Current_Instruction : Character;
      begin
         Ada.Text_IO.Put_Line ("Input_String " & Input_String);

         while Current_Pos <= Input_String'Last
         loop

            Current_Instruction := Input_String (Current_Pos);

            case Last_Input is
               when 'r' =>
                  Reordered_Distance := @ + Wpt_Distance_Red (Current_Instruction);
               when 'o' =>
                  Reordered_Distance := @ + Wpt_Distance_Orange (Current_Instruction);
               when 'y' =>
                  Reordered_Distance := @ + Wpt_Distance_Yellow (Current_Instruction);
               when 'g' =>
                  Reordered_Distance := @ + Wpt_Distance_Green (Current_Instruction);
               when 'b' =>
                  Reordered_Distance := @ + Wpt_Distance_Blue (Current_Instruction);
               when 'v' =>
                  Reordered_Distance := @ + Wpt_Distance_Violet (Current_Instruction);
               when others =>
                  null;
            end case;

            Current_Pos := @ + 1;

            Last_Input := Current_Instruction;
         end loop;

      end;

      Ada.Text_IO.Put_Line ("Distance " & Distance'Image);
      Ada.Text_IO.Put_Line ("Reordered_Distance " & Reordered_Distance'Image);

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day2_2026;
