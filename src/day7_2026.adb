with Ada.Strings.Fixed;
with Ada.Strings.Hash;
with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with Ada.Containers.Doubly_Linked_Lists;
with Ada.Containers.Indefinite_Hashed_Maps;

with Gnat.String_Split;

package body Day7_2026 is

   --     --- Day 7: Lava Flows ---
   --  The Elves bring the train to a stop at the base of a large volcano. An entire barrel of quantum uncertainty has been buried here under the ash and volcanic rock for security reasons.
   --
   --  For additional security reasons (and definitely not just because the Elf responsible for bringing the shovel forgot to bring the shovel), the Elves didn't bring the shovel.
   --
   --  Fortunately, there is an emergency backup shovel nearby, which can be found by following the very convenient emergency backup shovel location instructions (your puzzle input) that one of the Elves keeps taped to the inside of his hat at all times.
   --
   --  The location instructions describe a set of 2D locations, each named by a unique sequence of capital letters. The locations are described in the following ways:
   --
   --  X is at 123,456 means that location X is at coordinates 123,456.
   --  Y is -2,+8 from X means that location Y's coordinates can be found by starting at location X and then going -2,+8 from there. (So, if X were at 123,456, then Y would be at 121,464.)
   --  Z is between X and Y means that location Z is exactly halfway between locations X and Y. (So, if X were at 123,456 and Y were at 121,464, then Z would be at 122,460.)
   --  For example:
   --
   --  A is at 10606,13707
   --  B is +17,-161 from A
   --  C is -91,+60 from D
   --  E is at 10379,13888
   --  G is +0,-0 from H
   --  SHOVEL is between F and C
   --  F is at 9960,13817
   --  D is between E and B
   --  You can find the SHOVEL by following the instructions as necessary:
   --
   --  SHOVEL is between F and C. F is at 9960,13817, but C is unknown.
   --  C is -91,+60 from D, but the location of D is unknown.
   --  D is between E (at 10379,13888) and B (unknown).
   --  B is +17,-161 from A (which is at 10606,13707). So, B must be at 10623,13546.
   --  Now that B and E are known, D must be exactly halfway between them at 10501,13717.
   --  That means C must be at 10410,13777 (-91,+60 from D).
   --  Since SHOVEL is exactly halfway between F (9960,13817) and C, SHOVEL must be at 10185,13797.
   --  So, in this example, the SHOVEL is at 10185,13797.
   --
   --  As he hands you the document from the inside of his hat, the Elf warns you to be careful; there are a lot of extra unrelated instructions in there for non-shovel things. What are the coordinates of the SHOVEL?
   --
   --  Your puzzle answer was 15684,14878.
   --
   --     --- Part Two ---
   --  The Elves excitedly locate the shovel under a pile of excellent metamorphic rocks! Unfortunately, there's another problem.
   --
   --  As an even further layer of security, the Elves also don't actually know where the barrel of quantum uncertainty was buried.
   --
   --  Fortunately, the Elf who gave you the instructions remembers one important detail: they buried it under a giant X.
   --
   --  Check your location instructions again. What are the coordinates of the X?

   type Instruction_Name_Type is (Location, Add_Offset, Mid_Point, None);

   type Instruction_Type (Instruction : Instruction_Name_Type) is
      record
         Variable_Name : Ada.Strings.Unbounded.Unbounded_String;
         case Instruction is
            when Location =>
               X_Pos         : Integer;
               Y_Pos         : Integer;
            when Add_Offset =>
               X_Offset      : Integer;
               Y_Offset      : Integer;
               Variable_Dest : Ada.Strings.Unbounded.Unbounded_String;
            when Mid_Point =>
               Variable_A    : Ada.Strings.Unbounded.Unbounded_String;
               Variable_B    : Ada.Strings.Unbounded.Unbounded_String;
            when None =>
               null;
         end case;
      end record;

   type Instruction_Access_Type is access all Instruction_Type;

   function "=" (A, B : in Instruction_Access_Type) return Boolean;

   package Instruction_List is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Instruction_Access_Type,
                                                                       "="          => "=");

   function "=" (A, B : in Instruction_Access_Type) return Boolean
   is
   begin
      return A.all = B.all;
   end "=";

   type Variable_Type is
      record
         Variable_Name : Ada.Strings.Unbounded.Unbounded_String;
         Coord_X       : Integer;
         Coord_Y       : Integer;
         Variable_Set  : Boolean;
      end record;

   type Variable_Access_Type is access all Variable_Type;

   package Variable_Hashed_Maps is new
     Ada.Containers.Indefinite_Hashed_Maps
       (Key_Type        => String,
        Element_Type    => Variable_Access_Type,
        Hash            => Ada.Strings.Hash,
        Equivalent_Keys => "=");

   --  keep the instructions and the variable separate
   --  in the main input there are repeats
   --  e.g. a is between c and d
   --       a is between c and e
   --
   --  if we store all the instructions, then we can get the second for
   --  free if we do a backwards instruction
   --
   --  e.g. a is between c and d       solved
   --       a = (c + d) / 2
   --       e = (a * 2) - c
   --
   --  we could keep track of the mimics, but that's more effort than re-calculating

   Input_Instruction_List : Instruction_List.List;

   Input_Variables : Variable_Hashed_Maps.Map;

   procedure Get_Input (S : Ada.Text_IO.File_Type)
   is

      USV : Ada.Strings.Unbounded.Unbounded_String;

      Variable_A : Ada.Strings.Unbounded.Unbounded_String;
      Variable_B : Ada.Strings.Unbounded.Unbounded_String;
      Variable_C : Ada.Strings.Unbounded.Unbounded_String;
      Variable_D : Ada.Strings.Unbounded.Unbounded_String;

      Variable_B_Int : Integer;
      Variable_C_Int : Integer;

      Split_String : GNAT.String_Split.Slice_Set;

      Comma_Separator_Index : Natural;

      Current_Instruction : Instruction_Access_Type;

      New_Variable  : Variable_Access_Type;
      New_Variable2 : Variable_Access_Type;
      New_Variable3 : Variable_Access_Type;

   begin

      while not Ada.Text_IO.End_Of_File (S) loop

         USV := Ada.Strings.Unbounded.Text_IO.Get_Line (S);

         if Ada.Strings.Unbounded.Index (Source  => USV,
                                         Pattern => "is at") /= 0
         then
            Gnat.String_Split.Create (S          => Split_String,
                                      From       => Ada.Strings.Unbounded.To_String (USV),
                                      Separators => " ",
                                      Mode       => Gnat.String_Split.Multiple);

            Variable_A := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 1));

            Comma_Separator_Index := Ada.Strings.Fixed.Index (Source  => Gnat.String_Split.Slice (Split_String, 4),
                                                              Pattern => ",");

            Variable_B_Int := Integer'Value (Gnat.String_Split.Slice (Split_String, 4) (Gnat.String_Split.Slice (Split_String, 4)'First .. Comma_Separator_Index - 1));
            Variable_C_Int := Integer'Value (Gnat.String_Split.Slice (Split_String, 4) (Comma_Separator_Index + 1 .. Gnat.String_Split.Slice (Split_String, 4)'Last));

            Current_Instruction := new Instruction_Type '(Instruction   => Location,
                                                          Variable_Name => Variable_A,
                                                          X_Pos         => Variable_B_Int,
                                                          Y_Pos         => Variable_C_Int);
            Input_Instruction_List.Append (Current_Instruction);

            New_Variable := new Variable_Type'(Variable_Name => Variable_A,
                                               Coord_X       => Variable_B_Int,
                                               Coord_Y       => Variable_C_Int,
                                               Variable_Set  => True);


            --  keep track of all the variables, but ensure we replace in this case if it has already been
            --  inserted because of another instruction - as in that case it would have been set 'false'
            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 1))
            then
               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 1),
                                        New_Item => New_Variable);
            else
               Input_Variables.Replace (Key      => Gnat.String_Split.Slice (Split_String, 1),
                                        New_Item => New_Variable);
            end if;

            Ada.Text_Io.Put_Line(Gnat.String_Split.Slice (Split_String, 1) & " is X: " & Variable_B_Int'Img & " Y: " & Variable_C_Int'Img);

         elsif Ada.Strings.Unbounded.Index (Source  => USV,
                                            Pattern => "between") /= 0
         then
            Gnat.String_Split.Create (S          => Split_String,
                                      From       => Ada.Strings.Unbounded.To_String (USV),
                                      Separators => " ",
                                      Mode       => Gnat.String_Split.Multiple);

            Variable_A := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 1));
            Variable_B := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 4));
            Variable_C := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 6));

            Current_Instruction := new Instruction_Type '(Instruction   => Mid_Point,
                                                          Variable_Name => Variable_A,
                                                          Variable_A    => Variable_B,
                                                          Variable_B    => Variable_C);
            Input_Instruction_List.Append (Current_Instruction);

            --  keep track of all the variables, but only include them if not already
            --  present
            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 1))
            then
               New_Variable := new Variable_Type'(Variable_Name => Variable_A,
                                                  Coord_X       => 0,
                                                  Coord_Y       => 0,
                                                  Variable_Set  => False);

               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 1),
                                        New_Item => New_Variable);
            end if;

            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 4))
            then
               New_Variable2 := new Variable_Type'(Variable_Name => Variable_B,
                                                   Coord_X       => 0,
                                                   Coord_Y       => 0,
                                                   Variable_Set  => False);

               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 4),
                                        New_Item => New_Variable2);
            end if;

            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 6))
            then
               New_Variable3 := new Variable_Type'(Variable_Name => Variable_C,
                                                   Coord_X       => 0,
                                                   Coord_Y       => 0,
                                                   Variable_Set  => False);

               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 6),
                                        New_Item => New_Variable3);
            end if;


         elsif Ada.Strings.Unbounded.Index (Source  => USV,
                                            Pattern => "from") /= 0
         then
            Gnat.String_Split.Create (S          => Split_String,
                                      From       => Ada.Strings.Unbounded.To_String (USV),
                                      Separators => " ",
                                      Mode       => Gnat.String_Split.Multiple);

            Variable_A := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 1));
            Variable_D := Ada.Strings.Unbounded.To_Unbounded_String (Gnat.String_Split.Slice (Split_String, 5));

            Comma_Separator_Index := Ada.Strings.Fixed.Index (Source  => Gnat.String_Split.Slice (Split_String, 3),
                                                              Pattern => ",");

            Variable_B_Int := Integer'Value (Gnat.String_Split.Slice (Split_String, 3) (Gnat.String_Split.Slice (Split_String, 3)'First .. Comma_Separator_Index - 1));
            Variable_C_Int := Integer'Value (Gnat.String_Split.Slice (Split_String, 3) (Comma_Separator_Index + 1 .. Gnat.String_Split.Slice (Split_String, 3)'Last));

            Current_Instruction := new Instruction_Type '(Instruction        => Add_Offset,
                                                          Variable_Name      => Variable_A,
                                                          X_Offset           => Variable_B_Int,
                                                          Y_Offset           => Variable_C_Int,
                                                          Variable_Dest      => Variable_D);
            Input_Instruction_List.Append (Current_Instruction);

            --  keep track of all the variables, but only include them if not already
            --  present
            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 1))
            then
               New_Variable := new Variable_Type'(Variable_Name => Variable_A,
                                                  Coord_X       => 0,
                                                  Coord_Y       => 0,
                                                  Variable_Set  => False);

               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 1),
                                        New_Item => New_Variable);
            end if;

            if not Input_Variables.Contains (Key => Gnat.String_Split.Slice (Split_String, 5))
            then
               New_Variable2 := new Variable_Type'(Variable_Name => Variable_D,
                                                   Coord_X       => 0,
                                                   Coord_Y       => 0,
                                                   Variable_Set  => False);

               Input_Variables.Include (Key      => Gnat.String_Split.Slice (Split_String, 5),
                                        New_Item => New_Variable2);
            end if;

         end if;

      end loop;

   end Get_Input;

   procedure Run is

      use type Ada.Strings.Unbounded.Unbounded_String;
      use type Instruction_List.Cursor;
      use type Variable_Hashed_Maps.Cursor;

      Input_File   : Ada.Text_IO.File_Type;

      Cursor : Instruction_List.Cursor;

      Current_Instruction : Instruction_Access_Type;

      Variable_Iter       : Variable_Hashed_Maps.Cursor;

      Variable_A          : Variable_Access_Type;

      Shovel : Variable_Access_Type;
      X : Variable_Access_Type;

      Unused_Count : Integer := 0;

      Last_Unused_Count : Integer := -1;

      procedure Process_Duplicates
      is

         Current_Instruction  : Instruction_Access_Type;
         Current_Instruction2 : Instruction_Access_Type;

         Cursor              : Instruction_List.Cursor;
         Cursor_2            : Instruction_List.Cursor;

         Variable_A : Variable_Access_Type;
         Variable_B : Variable_Access_Type;
         Variable_C : Variable_Access_Type;
         Variable_D : Variable_Access_Type;

         From_Variable : Variable_Access_Type;
         To_Variable   : Variable_Access_Type;

      begin

         Cursor := Instruction_List.First (Container => Input_Instruction_List);

         while Cursor /= Instruction_List.No_Element
         loop
            Current_Instruction := Instruction_List.Element (Position => Cursor);

            case Current_Instruction.Instruction is
               when Mid_Point  =>
                  Cursor_2 := Instruction_List.First (Container => Input_Instruction_List);

                  while Cursor_2 /= Instruction_List.No_Element
                  loop
                     if (Cursor /= Cursor_2)
                     then
                        Current_Instruction2 := Instruction_List.Element (Position => Cursor_2);
                        if Current_Instruction2.Instruction = Mid_Point
                        then
                           Variable_A := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A));
                           Variable_B := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B));
                           Variable_C := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction2.Variable_A));
                           Variable_D := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction2.Variable_B));

                           From_Variable := Null;
                           To_Variable   := Null;

                           if Current_Instruction2.Variable_Name = Current_Instruction.Variable_Name
                           then
                              if Current_Instruction.Variable_A = Current_Instruction2.Variable_A
                              then
                                 if not Variable_B.Variable_Set
                                 then
                                    From_Variable := Variable_D;
                                    To_Variable   := Variable_B;
                                 end if;
                                 if not Variable_D.Variable_Set
                                 then
                                    From_Variable := Variable_B;
                                    To_Variable   := Variable_D;
                                 end if;
                              end if;
                              if Current_Instruction.Variable_A = Current_Instruction2.Variable_B
                              then
                                 if not Variable_C.Variable_Set
                                 then
                                    From_Variable := Variable_B;
                                    To_Variable   := Variable_C;
                                 end if;
                                 if not Variable_B.Variable_Set
                                 then
                                    From_Variable := Variable_C;
                                    To_Variable   := Variable_B;
                                 end if;
                              end if;
                              if Current_Instruction.Variable_B = Current_Instruction2.Variable_A
                              then
                                 if not Variable_A.Variable_Set
                                 then
                                    From_Variable := Variable_D;
                                    To_Variable   := Variable_A;
                                 end if;
                                 if not Variable_D.Variable_Set
                                 then
                                    From_Variable := Variable_A;
                                    To_Variable   := Variable_D;
                                 end if;
                              end if;
                              if Current_Instruction.Variable_B = Current_Instruction2.Variable_B
                              then
                                 if not Variable_A.Variable_Set
                                 then
                                    From_Variable := Variable_C;
                                    To_Variable   := Variable_A;
                                 end if;
                                 if not Variable_C.Variable_Set
                                 then
                                    From_Variable := Variable_A;
                                    To_Variable   := Variable_C;
                                 end if;
                              end if;

                              if From_Variable /= null
                              then
                                 To_Variable.Coord_X := From_Variable.Coord_X;
                                 To_Variable.Coord_Y := From_Variable.Coord_Y;
                                 To_Variable.Variable_Set := From_Variable.Variable_Set;

                                 Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (To_Variable.Variable_Name) &
                                                         " between duplicated from " & Ada.Strings.Unbounded.To_String (From_Variable.Variable_Name));
                                 Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (To_Variable.Variable_Name) &
                                                         " is (" & To_Variable.Coord_X'Img & "," & To_Variable.Coord_Y'Img & ")");

                                 From_Variable := null;
                                 To_Variable   := null;
                              end if;

                              if Variable_A.Variable_Set and then Variable_B.Variable_Set
                              then
                                 if not Variable_C.Variable_Set and then not Variable_D.Variable_Set
                                 then
                                    Variable_C.Coord_X := Variable_A.Coord_X;
                                    Variable_C.Coord_Y := Variable_A.Coord_Y;
                                    Variable_C.Variable_Set := Variable_A.Variable_Set;

                                    Variable_D.Coord_X := Variable_B.Coord_X;
                                    Variable_D.Coord_Y := Variable_B.Coord_Y;
                                    Variable_D.Variable_Set := Variable_B.Variable_Set;

                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                            " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ")");
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_D.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_D.Variable_Name) &
                                                            " is (" & Variable_D.Coord_X'Img & "," & Variable_D.Coord_Y'Img & ")");

                                 end if;
                              end if;
                              if Variable_C.Variable_Set and then Variable_D.Variable_Set
                              then
                                 if not Variable_A.Variable_Set and then not Variable_B.Variable_Set
                                 then
                                    Variable_A.Coord_X := Variable_C.Coord_X;
                                    Variable_A.Coord_Y := Variable_C.Coord_Y;
                                    Variable_A.Variable_Set := Variable_C.Variable_Set;

                                    Variable_B.Coord_X := Variable_D.Coord_X;
                                    Variable_B.Coord_Y := Variable_D.Coord_Y;
                                    Variable_B.Variable_Set := Variable_D.Variable_Set;

                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name) &
                                                            " is (" & Variable_A.Coord_X'Img & "," & Variable_A.Coord_Y'Img & ")");
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_D.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name) &
                                                            " is (" & Variable_B.Coord_X'Img & "," & Variable_B.Coord_Y'Img & ")");
                                 end if;
                              end if;
                           else
                              if (Current_Instruction.Variable_A = Current_Instruction2.Variable_A and then
                                  Current_Instruction.Variable_B = Current_Instruction2.Variable_B)
                                or else
                                 (Current_Instruction.Variable_A = Current_Instruction2.Variable_B and then
                                  Current_Instruction.Variable_B = Current_Instruction2.Variable_A)
                              then
                                 Variable_A := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name));
                                 Variable_B := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction2.Variable_Name));

                                 if not Variable_A.Variable_Set and then Variable_B.Variable_Set
                                 then
                                    Variable_A.Coord_X := Variable_B.Coord_X;
                                    Variable_A.Coord_Y := Variable_B.Coord_Y;
                                    Variable_A.Variable_Set := Variable_B.Variable_Set;

                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name) &
                                                            " is (" & Variable_A.Coord_X'Img & "," & Variable_A.Coord_Y'Img & ")");

                                 elsif not Variable_B.Variable_Set and then Variable_A.Variable_Set
                                 then
                                    Variable_B.Coord_X := Variable_A.Coord_X;
                                    Variable_B.Coord_Y := Variable_A.Coord_Y;
                                    Variable_B.Variable_Set := Variable_A.Variable_Set;

                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name) &
                                                            " is set from " & Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name));
                                    Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_B.Variable_Name) &
                                                            " is (" & Variable_B.Coord_X'Img & "," & Variable_B.Coord_Y'Img & ")");
                                 end if;
                              end if;
                           end if;
                        end if;
                     end if;

                     Cursor_2 := Instruction_List.Next (Cursor_2);
                  end loop;

               when Add_Offset =>
                   Cursor_2 := Instruction_List.First (Container => Input_Instruction_List);

                  while Cursor_2 /= Instruction_List.No_Element
                  loop
                     if (Cursor /= Cursor_2)
                     then
                        Current_Instruction2 := Instruction_List.Element (Position => Cursor_2);
                        if Current_Instruction2.Instruction = Add_Offset
                          and then
                            Current_Instruction2.Variable_Name = Current_Instruction.Variable_Name
                            and then
                              Current_Instruction2.X_Offset = Current_Instruction.X_Offset
                              and then
                              Current_Instruction2.Y_Offset = Current_Instruction.Y_Offset
                        then
                           Variable_A := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Dest));
                           Variable_C := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction2.Variable_Dest));
                           if Variable_A.Variable_Set and then not Variable_C.Variable_Set
                           then
                              Variable_C.Coord_X := Variable_A.Coord_X;
                              Variable_C.Coord_Y := Variable_A.Coord_Y;
                              Variable_C.Variable_Set := True;

                              Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                      " duplicated from " & Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name));
                              Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                      " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ")");

                           end if;
                           if Variable_C.Variable_Set and then not Variable_A.Variable_Set
                           then
                              Variable_A.Coord_X := Variable_C.Coord_X;
                              Variable_A.Coord_Y := Variable_C.Coord_Y;
                              Variable_A.Variable_Set := True;

                              Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name) &
                                                      " duplicated from " & Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name));
                              Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                      " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ")");

                           end if;
                        end if;
                     end if;

                     Cursor_2 := Instruction_List.Next (Cursor_2);
                  end loop;
               when others =>
                  null;
            end case;

            Cursor := Instruction_List.Next (Cursor);
         end loop;

      end Process_Duplicates;

      procedure Process_Single_Instruction (Current_Instruction : in Instruction_Access_Type)
      is
         From_Instruction1   : Instruction_Access_Type;
         From_Instruction2   : Instruction_Access_Type;
         Between_Instruction : Instruction_Access_Type;

         From_Instruction1_Name : Ada.Strings.Unbounded.Unbounded_String;
         From_Instruction2_Name : Ada.Strings.Unbounded.Unbounded_String;

         Variable_A : Variable_Access_Type;
         Variable_B : Variable_Access_Type;
         Variable_C : Variable_Access_Type;
         Variable_D : Variable_Access_Type;

         From_Iter_1   : Instruction_List.Cursor;
         From_Iter_2   : Instruction_List.Cursor;
         Between_Iter  : Instruction_List.Cursor;

         Skip            : Boolean;
         Local_X_Offset1 : Integer;
         Local_Y_Offset1 : Integer;
         Local_X_Offset2 : Integer;
         Local_Y_Offset2 : Integer;

      begin

         case Current_Instruction.Instruction is
            when Location =>
               null;
            when Add_Offset =>
               Variable_A := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Dest));
               Variable_B := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name));

               if not Variable_A.Variable_Set or else not Variable_B.Variable_Set
               then
                  if Input_Variables.Contains (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Dest))
                  then
                     if Variable_A.Variable_Set
                     then
                        Variable_B.Coord_X := Variable_A.Coord_X + Current_Instruction.X_Offset;
                        Variable_B.Coord_Y := Variable_A.Coord_Y + Current_Instruction.Y_Offset;

                        Variable_B.Variable_Set := True;
                     end if;
                  end if;

                  --  Do a reverse calculation if we have the answer but not the source
                  if not Variable_A.Variable_Set and then Variable_B.Variable_Set
                  then
                     Variable_A.Coord_X := Variable_B.Coord_X - Current_Instruction.X_Offset;
                     Variable_A.Coord_Y := Variable_B.Coord_Y - Current_Instruction.Y_Offset;

                     Variable_A.Variable_Set := True;
                  end if;

                  if (Variable_A.Variable_Set or else Variable_B.Variable_Set)
                  then
                     Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                             " is offset from " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Dest) &
                                             " by (" & Current_Instruction.X_Offset'Img & "," & Current_Instruction.Y_Offset'Img & ")");
                     Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                             " is (" & Variable_A.Coord_X'Img & "," & Variable_A.Coord_Y'Img & ")" &
                                             " (" & Variable_B.Coord_X'Img & "," & Variable_B.Coord_Y'Img & ")");
                  end if;
               end if;

            when Mid_Point =>
               Variable_A := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A));
               Variable_B := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B));

               Variable_C := Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name));

               if not Variable_A.Variable_Set  or else not Variable_B.Variable_Set or else not Variable_C.Variable_Set
               then
                  if Input_Variables.Contains (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A))
                    and then
                      Input_Variables.Contains (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B))
                  then
                     if Variable_A.Variable_Set and then Variable_B.Variable_Set
                     then
                        Variable_C.Coord_X := (Variable_A.Coord_X + Variable_B.Coord_X) / 2;
                        Variable_C.Coord_Y := (Variable_A.Coord_Y + Variable_B.Coord_Y) / 2;

                        Variable_C.Variable_Set := True;

                        Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                                " is between " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A) &
                                                " and " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B));
                        Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                                " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ")");
                     end if;
                  end if;

               --  Do reverse calculations if we have the answer and 1 of the sources
               if not Variable_A.Variable_Set and then Variable_B.Variable_Set and then Variable_C.Variable_Set
               then
                  Variable_A.Coord_X := (Variable_C.Coord_X * 2) - Variable_B.Coord_X;
                  Variable_A.Coord_Y := (Variable_C.Coord_Y * 2) - Variable_B.Coord_Y;

                  Variable_A.Variable_Set := True;

                  Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                          " is between " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A) &
                                          " and " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B));
                  Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                          " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ") - setting first");
               end if;

               if Variable_A.Variable_Set and then not Variable_B.Variable_Set and then Variable_C.Variable_Set
               then
                  Variable_B.Coord_X := (Variable_C.Coord_X * 2) - Variable_A.Coord_X;
                  Variable_B.Coord_Y := (Variable_C.Coord_Y * 2) - Variable_A.Coord_Y;

                  Variable_B.Variable_Set := True;

                  Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                          " is between " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_A) &
                                          " and " & Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_B));
                  Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Current_Instruction.Variable_Name) &
                                          " is (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ") - setting second");

                  end if;
               end if;

               --  ok - for Part II we have some instructions that are unsolveable by just filling in the blanks
               --  so we have to find other ways of computing some of the equations
               --  one way to do this is to see if we have repeating mid-points
               --  because if they are on the same line, we can eliminate having to know
               --  the start/end and just compute a mid-point
               --  this will then give us a new result, which hopefully gives us enough of a cascade
               --  to get to the end
               --  A is between B and C      A is known
               --  B is Z from D
               --  C is Z from E
               --
               --  F is between D and E
               --
               --  therefore A = (B + C) / 2
               --
               --  therefore F = (B + Z + C + Z) / 2
               --            F = (B + C + 2Z) / 2
               --            F = (B + C) / 2 + Z
               --            F = A + Z
               if Variable_C.Variable_Set
               then
                  From_Iter_1  := Instruction_List.First (Container => Input_Instruction_List);

                  while From_Iter_1 /= Instruction_List.No_Element
                  loop
                     From_Instruction1 := Instruction_List.Element (Position => From_Iter_1);
                     if From_Instruction1.Instruction = Add_Offset
                     then
                        Skip := False;
                        if Variable_A.Variable_Name = From_Instruction1.Variable_Dest
                        then
                           Local_X_Offset1 := From_Instruction1.X_Offset;
                           Local_Y_Offset1 := From_Instruction1.Y_Offset;
                           From_Instruction1_Name := From_Instruction1.Variable_Name;
                        elsif Variable_A.Variable_Name = From_Instruction1.Variable_Name
                        then
                           Local_X_Offset1 := -From_Instruction1.X_Offset;
                           Local_Y_Offset1 := -From_Instruction1.Y_Offset;
                           From_Instruction1_Name := From_Instruction1.Variable_Dest;
                        else
                           Skip := True;
                        end if;

                        if not Skip
                        then
                           From_Iter_2  := Instruction_List.First (Container => Input_Instruction_List);
                           while From_Iter_2 /= Instruction_List.No_Element
                           loop
                              From_Instruction2 := Instruction_List.Element (Position => From_Iter_2);

                              if From_Instruction2.Instruction = Add_Offset
                              then
                                 Skip := False;
                                 if Variable_B.Variable_Name = From_Instruction2.Variable_Dest
                                 then
                                    Local_X_Offset2 := From_Instruction2.X_Offset;
                                    Local_Y_Offset2 := From_Instruction2.Y_Offset;
                                    From_Instruction2_Name := From_Instruction2.Variable_Name;
                                 elsif Variable_B.Variable_Name = From_Instruction2.Variable_Name
                                 then
                                    Local_X_Offset2 := -From_Instruction2.X_Offset;
                                    Local_Y_Offset2 := -From_Instruction2.Y_Offset;
                                    From_Instruction2_Name := From_Instruction2.Variable_Dest;
                                 else
                                    Skip := True;
                                 end if;

                                 if not Skip and then
                                   Local_X_Offset1 = Local_X_Offset2 and then
                                   Local_Y_Offset1 = Local_Y_Offset2
                                 then
                                    Between_Iter := Instruction_List.First (Container => Input_Instruction_List);
                                    while Between_Iter /= Instruction_List.No_Element
                                    loop
                                       Between_Instruction := Instruction_List.Element (Position => Between_Iter);

                                       if Between_Instruction.Instruction = Mid_Point
                                         and then
                                           ((Between_Instruction.Variable_A = From_Instruction1_Name
                                             and then
                                             Between_Instruction.Variable_B = From_Instruction2_Name)
                                            or else
                                              (Between_Instruction.Variable_A = From_Instruction2_Name
                                               and then
                                               Between_Instruction.Variable_B = From_Instruction1_Name))
                                       then
                                          Variable_D :=
                                            Input_Variables.Element (Key => Ada.Strings.Unbounded.To_String (Between_Instruction.Variable_Name));

                                          if not Variable_D.Variable_Set
                                          then
                                             Variable_D.Coord_X := Variable_C.Coord_X + Local_X_Offset1;
                                             Variable_D.Coord_Y := Variable_C.Coord_Y + Local_Y_Offset1;

                                             Variable_D.Variable_Set := Variable_C.Variable_Set;

                                             Ada.Text_Io.Put_Line ("Setting " & Ada.Strings.Unbounded.To_String (Between_Instruction.Variable_Name) &
                                                                     " from " & Ada.Strings.Unbounded.To_String (Variable_C.Variable_Name) &
                                                                     " and (" & Variable_C.Coord_X'Img & "," & Variable_C.Coord_Y'Img & ")");
                                          end if;
                                       end if;

                                       Instruction_List.Next (Between_Iter);

                                    end loop;
                                 end if;
                              end if;
                              Instruction_List.Next (From_Iter_2);
                           end loop;
                        end if;
                     end if;

                     Instruction_List.Next (From_Iter_1);

                  end loop;
               end if;

            when None =>
               null;
         end case;
      end Process_Single_Instruction;

   begin
      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day7_2026.txt");

      Get_Input (Input_File);

      Shovel := Input_Variables.Element (Key => "SHOVEL");
      X := Input_Variables.Element (Key => "X");

      --  keep going until we don't solve anything else
      --  hopefully, this means we have the answers to x and shovel
      --  this way will trap the invalid instructions that have no answers
      --  at all
      while Unused_Count /= Last_Unused_Count
      loop

         Last_Unused_Count := Unused_Count;

         Process_Duplicates;

         Cursor := Instruction_List.First (Container => Input_Instruction_List);

         while Cursor /= Instruction_List.No_Element
         loop
            Current_Instruction := Instruction_List.Element (Position => Cursor);

            Process_Single_Instruction(Current_Instruction => Current_Instruction);

            Cursor := Instruction_List.Next (Cursor);
         end loop;

         Variable_Iter := Input_Variables.First;
         Unused_Count := 0;

         --  count how many answers are still uncomputed - we could also have done this
         --  by keeping track of the number of unsolved instructions
         --  we just want a way to abandon the main loop when we haven't solved anything this time
         while Variable_Iter /= Variable_Hashed_Maps.No_Element
         loop
            Variable_A := Variable_Hashed_Maps.Element (Position => Variable_Iter);
            if not Variable_A.Variable_Set
            then
               --  Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name));
               Unused_Count := @ + 1;
            end if;
            Variable_Hashed_Maps.Next (Position => Variable_Iter);
         end loop;

         Ada.Text_IO.Put_Line ("Unused_Count " & Unused_Count'Img);

      end loop;

      Ada.Text_IO.Put_Line("Shovel " & Shovel.Coord_X'Img & "," & Shovel.Coord_Y'Img);
      Ada.Text_IO.Put_Line("X " & X.Coord_X'Img & "," & X.Coord_Y'Img);

      Unused_Count := 0;
      Variable_Iter := Input_Variables.First;

      while Variable_Iter /= Variable_Hashed_Maps.No_Element
      loop
         Variable_A := Variable_Hashed_Maps.Element (Position => Variable_Iter);
         if not Variable_A.Variable_Set
         then
            Ada.Text_Io.Put_Line (Ada.Strings.Unbounded.To_String (Variable_A.Variable_Name));
            Unused_Count := @ + 1;
         end if;
         Variable_Hashed_Maps.Next(Position => Variable_Iter);
      end loop;

      Ada.Text_IO.Put_Line("Unused_Count " & Unused_Count'Img);

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day7_2026;
