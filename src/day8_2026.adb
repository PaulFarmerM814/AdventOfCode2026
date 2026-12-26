with Ada.Strings.Unbounded;
with Ada.Text_IO;

with Ada.Numerics.Long_Elementary_Functions;

package body Day8_2026 is

--     --- Day 8: Word Pass ---
--  This mountain pass is the only entrance to a large underground neutrino collector, and so the Elves made sure to put a dedicated train station here for easy neutrino transportation.
--
--  To access the facility, you need to know a special word which acts as the password for the pass. The pass password word used to be too easy to guess, so now the Elves instead generate it anticryptographically from a seed and some parameters (your puzzle input). Once generated, you can pass the pass password word challenge by passing the pass password word to the pass facility warden.
--
--  The seed is a small string of letters that act as the starting point for the string extension algorithm. The algorithm lets you generate a much longer string of letters from the seed. The parameters tell you which letters in the much longer string are the actual password.
--
--  The algorithm extends the seed into a much longer string over a series of steps. Each step takes the string from the previous step as input and produces a new, longer string. (On step 1, there is no previous step, and so its input is the seed.)
--
--  On each step N (starting with N=1), find the N letters that start from the Nth letter in the string, and copy those letters in the reverse order to the end of the string. So, step 1 would use just the first letter of the string, step 2 would use the 2 letters starting with the 2nd letter in the string, step 3 would use the 3 letters starting with the 3rd letter in the string, and so on.
--
--  For example, suppose you had the following situation:
--
--  Seed: abcde
--  Password start: 60
--  Password length: 8
--  First, use the algorithm to extend the seed until it is long enough to contain the password. In this diagram, ^ points at the letters that are about to be copied, and v points at where those letters ended up (in reverse order) after that step completed:
--
--  Step 1:
--  abcde
--  ^    v
--  abcdea
--
--  Step 2:
--  abcdea
--   ^^   vv
--  abcdeacb
--
--  Step 3:
--  abcdeacb
--    ^^^   vvv
--  abcdeacbedc
--
--  Step 4:
--  abcdeacbedc
--     ^^^^    vvvv
--  abcdeacbedccaed
--
--  Step 5:
--  abcdeacbedccaed
--      ^^^^^      vvvvv
--  abcdeacbedccaedebcae
--
--  Step 6:
--  abcdeacbedccaedebcae
--       ^^^^^^         vvvvvv
--  abcdeacbedccaedebcaecdebca
--
--  Step 7:
--  abcdeacbedccaedebcaecdebca
--        ^^^^^^^             vvvvvvv
--  abcdeacbedccaedebcaecdebcaaccdebc
--
--  Step 8:
--  abcdeacbedccaedebcaecdebcaaccdebc
--         ^^^^^^^^                  vvvvvvvv
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb
--
--  Step 9:
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb
--          ^^^^^^^^^                        vvvvvvvvv
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
--
--  Step 10:
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
--           ^^^^^^^^^^                               vvvvvvvvvv
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
--
--  Step 11:
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
--            ^^^^^^^^^^^                                       vvvvvvvvvvv
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
--  Once the string is long enough to contain the password, it can be read from the string based on the "Password start" and "Password length" parameters:
--
--  Password starting at 60th letter, 8 letters long:
--  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
--                                                             ^^^^^^^^
--  So, in this example, the password is dceacbed.
--
--  Using the seed, password start, and password length given to you by the Elves, what is the password?
--
--  --- Part Two ---
--  The pass facility warden says the pass password word does not pass. The Elves look worried for a moment, but then realize they forgot to tell you about a recent change to the security protocol:
--
--  You need to add 100000000000000 to the "Password start" value.
--
--  So, using the same example as before:
--
--  Seed: abcde
--  Password start: 60
--  Password length: 8
--  The actual password start value you would need to use in this example is 100000000000060. After running the string extension algorithm a bit longer, you can find the correct password in the extended string by looking at the 8 letters starting with the 100000000000060th letter: edebcaac.
--
--  Add 100000000000000 to your password start. What is the new password?

   Password_String : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.To_Unbounded_String ("swbchgpd");
   Password_String_I : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   Password_String_II : Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Null_Unbounded_String;
   Password_Start : constant Long_Long_Integer := 1267;
   Password_Length : constant Long_Long_Integer := 16;

   Password_Seed : constant String := "swbchgpd";


   Password_Start_II : constant Long_Long_Integer := 100000000000000 + 1267;

   procedure Run is

      use type Ada.Strings.Unbounded.Unbounded_String;

      Start_Point : Natural := 1;
      Substring_Length : Natural := 1;

     --  Core Formulas
      --
      --  First (n) positive integers: (S = n(n+1)/2)
      --  Any consecutive integer range (arithmetic sequence):
      --   (S = n (a + l)/2), where (a) is the first integer, (l) is the last integer, and (n = (l - a) + 1) is the count of integers.
      --  First (n) positive odd integers: (S = n^2).
      --  First (n) positive even integers:(S = n(n + 1)).

      --  The Part 2 has to use maths as we can't repeat the part I algorithm (brute force) as we run out of numbers and time!
      --
      --  each step n appends n characters, meaning the encoding string grows by triangular numbers:
      --     T_n = n (n + 1)/2
      --
      --  1. Find the offset: Let t = p - length(seed)  where p is the password position we are interested in
      --
      --  2. Find which step n wrote index p:
      --     Solve n (n - 1) / 2 <= t < n (n + 1) / 2 :
      --     n = sqrt(8t + 1)-1) / 2 + 1

      --  4. Map back to the source index:
      --    Step n copied n characters starting at 0 - based index n - 1 in reverse order.
      --    Therefore, the character at offset o came from :
      --    o = t - (n - 1) n / 2 which means p_last = 2n - 2 - o
      --
      --  5. Repeat: Loop until p < len(seed), then read seed(p).
      function Char_At (Seed : in String;
                        Pos  : in Long_Long_Integer) return String
      is

         Seed_Length : constant Long_Long_Integer := Long_Long_Integer (Seed'Length);
         P : Long_Long_Integer := Pos;
         T : Long_Long_Integer;
         N : Long_Long_Integer;
         Offset : Long_Long_Integer;

      begin

         while P >= Seed_Length
         loop
            T := P - Seed_Length;
            N := Long_Long_Integer ((Ada.Numerics.Long_Elementary_Functions.Sqrt (8.0 * Long_Float(T) + 1.0) - 1.0) / 2.0 + 1.0);
            while N * (N - 1) / 2 > T
            loop
               N := @ - 1;
            end loop;
            while (N + 1) * N / 2 <= T
            loop
               N := @ + 1;
            end loop;
            Offset := T - (N - 1) * N / 2;
            P := 2 * N - 2 - Offset;
         end loop;
         return "" & Seed (Integer (P + 1));
      end Char_At;

   begin

      while Ada.Strings.Unbounded.Length (Source => Password_String) < Natural (Password_Start + Password_Length - 1)
      loop

         for X in reverse Start_Point .. Start_Point + Substring_Length - 1
         loop
            Password_String := Password_String & Ada.Strings.Unbounded.Element (Source => Password_String,
                                                                                Index  => X);
         end loop;

         Start_Point := @ + 1;
         Substring_Length := @ + 1;

      end loop;

      --  find each seed character based on the password offset
      --  include the first password as a double check
      for X in 0 .. Password_Length - 1
      loop
         Password_String_II := @ & Char_At(Password_Seed, Password_Start_II + X - 1);
         Password_String_I := @ & Char_At(Password_Seed, Password_Start + X - 1);
      end loop;

      Ada.Text_Io.Put_Line ("Password   " & Ada.Strings.Unbounded.Slice (Source => Password_String,
                                                                       Low    => Natural (Password_Start),
                                                                       High   => Natural (Password_Start + Password_Length - 1)));

      Ada.Text_IO.Put_Line("Password 1 " & Ada.Strings.Unbounded.To_String(Password_String_I));
      Ada.Text_IO.Put_Line("Password 2 " & Ada.Strings.Unbounded.To_String(Password_String_II));

   end Run;

end Day8_2026;
