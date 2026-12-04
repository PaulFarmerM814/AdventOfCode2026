with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with GNAT.HTable;

package body Day1_2026 is

   type Occurrence_Count_T is
      record
         Key : Long_Long_Integer := -1;
         Occurs : Long_Long_Integer := -1;
      end record;

   type Occurrence_Count_Access_T is access all Occurrence_Count_T;

   No_Element : constant Occurrence_Count_Access_T := Null;

   type Top_T is array (1 .. 3) of Occurrence_Count_T;

   type Index_T is new Integer range 1..999;

   Bottom_Occurrance : constant Occurrence_Count_T := (Key    => -1,
                                                       Occurs => Long_Long_Integer'Last);

   Top_3    : Top_T;
   Bottom_3 : Top_T := (others => Bottom_Occurrance);

   function Hash  (F : Long_Long_Integer)      return Index_T;
   function Equal (F1, F2 : Long_Long_Integer) return Boolean;

   package Occurrence_Hash is new GNAT.HTable.Simple_HTable (Header_Num => Index_T,
                                                             Element    => Occurrence_Count_Access_T,
                                                             No_Element => No_Element,
                                                             Key        => Long_Long_Integer,
                                                             Hash       => Hash,
                                                             Equal      => Equal);

   function Hash  (F : Long_Long_Integer)
                   return Index_T
   is
   begin
      return Index_T(f rem Long_Long_Integer(Integer'Last));
   end Hash;

   function Equal (F1, F2 : Long_Long_Integer)
                   return Boolean
   is
   begin
      return F1 = F2;
   end Equal;

   Total : Long_Long_Integer := 0;

   procedure Get_Input (S              : in     Ada.Text_IO.File_Type;
                        Package_Id     :    out Long_Long_Integer)
   is

      USV : constant Ada.Strings.Unbounded.Unbounded_String :=
        Ada.Strings.Unbounded.Text_IO.Get_Line (S);

      SV : constant String := Ada.Strings.Unbounded.To_String (USV);

   begin

      Package_Id := Long_Long_Integer'Value(SV (SV'First .. SV'Last));

      Ada.Text_IO.Put_Line (Item => Package_Id'Img);

   end Get_Input;

   procedure run is

      Input_File   : Ada.Text_IO.File_Type;

      Existing_Element : Occurrence_Count_Access_T;

      New_Package      : Long_Long_Integer;

      New_Element : Occurrence_Count_Access_T;

   begin

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day1_2026.txt");

      while not Ada.Text_IO.End_Of_File (Input_File) loop

         Get_Input (Input_File, New_Package);

         Existing_Element := Occurrence_Hash.Get (K => New_Package);

         if (Existing_Element = No_Element)
         then
            New_Element := new Occurrence_Count_T'(Key => New_Package, Occurs => 1);
            Existing_Element := New_Element;
            Occurrence_Hash.Set (New_Package, New_Element);
         else
            Existing_Element.Occurs := @ + 1;
         end if;

         if (Existing_Element.Occurs > Top_3 (1).Occurs)
         then
            Top_3 (1) := (Key => New_Package, Occurs => Existing_Element.Occurs);
         elsif (Existing_Element.Occurs > Top_3 (2).Occurs)
         then
            Top_3 (2) := (Key => New_Package, Occurs => Existing_Element.Occurs);
         elsif (Existing_Element.Occurs > Top_3 (3).Occurs)
         then
            Top_3 (3) := (Key => New_Package, Occurs => Existing_Element.Occurs);
         end if;

      end loop;

      Existing_Element := Occurrence_Hash.Get_First;

      while (Existing_Element /= No_Element)
      loop
         if ((Existing_Element.Occurs < Bottom_3 (1).Occurs)
             or else
             Bottom_3 (1).Key = -1)
         then
            Bottom_3 (3) := Bottom_3 (2);
            Bottom_3 (2) := Bottom_3 (1);
            Bottom_3 (1) := Existing_Element.all;
         elsif ((Existing_Element.Occurs < Bottom_3 (2).Occurs)
                or else
                Bottom_3(2).Key = -1)
         then
            Bottom_3 (3) := Bottom_3 (2);
            Bottom_3 (2) := Existing_Element.all;
         elsif ((Existing_Element.Occurs < Bottom_3 (3).Occurs)
                or else
               Bottom_3(3).Key = -1)
         then
            Bottom_3 (3) := Existing_Element.all;
         end if;

         Existing_Element := Occurrence_Hash.Get_Next;
      end loop;

      Ada.Text_IO.Close(Input_File);

      Ada.Text_IO.Put_Line("Top 3 " & Long_Long_Integer'Image(Top_3(1).Key * Top_3(2).Key * Top_3(3).Key));
      Ada.Text_IO.Put_Line("Bottom 3 " & Long_Long_Integer'Image(Bottom_3(1).Key * Bottom_3(2).Key * Bottom_3(3).Key));

   end run;

end Day1_2026;
