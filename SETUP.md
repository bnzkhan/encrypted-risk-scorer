# Setup

You will be assigned a VM for the Seattle Hackathon, along with its address and
login. If you have trouble getting connected to it, talk to an event moderator.

These steps are for macOS and Linux. On Windows, use the same steps with the
commands under [Windows](#windows) below; no WSL or extra install is needed.

Your laptop needs `git`, `ssh` and `rsync`. macOS includes all three. Most
Linux systems do too; if `rsync` is missing, install it first (Debian or
Ubuntu: `sudo apt install rsync`). Step 4 uses `npx`, which comes with Node.js.

## Once

1. Create your repository from this template and clone it to your laptop.

   Already have a project? Keep its repository and add the template to it
   instead (run in your project's folder, with a clone of this template
   beside it):

   ```bash
   T=../niobium-hackathon-app-template
   cp -n $T/vm.sh $T/vm.env.example $T/AGENTS.md $T/CLAUDE.md $T/SETUP.md .
   cat $T/.gitignore >> .gitignore       # append; keep your own lines
   ```

   `cp -n` does not overwrite. If your project already has an `AGENTS.md`,
   append the template's to it; if it has a `CLAUDE.md`, add the line
   `@AGENTS.md` to it. A `niobium-client/` folder or submodule in your project
   is never copied to the VM, which has its own. If your project has other
   large files the VM does not need, list them in a `.vmignore` file before
   step 3. Then continue with step 2 in your project's folder.
2. Let your laptop log in to your VM without a password prompt (run this in
   your own terminal; the username is always `fog`):

   ```bash
   ssh-copy-id fog@YOUR.VM.ADDRESS
   ```

3. Tell the template where your VM is:

   ```bash
   cp vm.env.example vm.env              # then edit VM_HOST
   ./vm.sh "fog list | tail -3"          # confirms the connection and your Fog login
   ```

4. Install the FHE design skill into this folder:

   ```bash
   npx skills add NiobiumInc/niobium-skills --skill fhe-application-design
   ```

## Build your app

Start your coding agent in this folder and describe the application you want.
`AGENTS.md` tells the agent how this setup works: everything builds and runs on
the VM through `./vm.sh "<command>"`.

Commit and push from your laptop as usual. Keys, ciphertexts and build output
stay on the VM. `vm.env` holds your VM's address and is never committed.

## Windows

Windows 10 and 11 already include everything needed (PowerShell, `ssh`, `scp`
and `tar`). Use `.\vm.cmd` wherever these instructions say `./vm.sh`. Run the
commands below in PowerShell, in your project's folder.

Step 2, let your laptop log in to your VM without a password prompt:

```powershell
ssh-keygen -t ed25519      # only if you have no SSH key yet; press Enter at each prompt
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh fog@YOUR.VM.ADDRESS "mkdir -p .ssh && chmod 700 .ssh && tr -d '\r' >> .ssh/authorized_keys && chmod 600 .ssh/authorized_keys"
```

Step 3, tell the template where your VM is:

```powershell
copy vm.env.example vm.env             # then edit VM_HOST
.\vm.cmd "fog list | tail -3"          # confirms the connection and your Fog login
```

Step 4 is the same `npx` command.

Adding the template to an existing project (step 1): copy `vm.cmd` and
`vm.ps1` as well as the files listed there, and append the template's
`.gitignore` to your own.
