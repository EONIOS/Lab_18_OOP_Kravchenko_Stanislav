using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Windows.Forms;

namespace Laboratorka18
{
    public partial class Form1 : Form
    {
        ListView processList = new ListView();

        Button btnRefresh = new Button();
        Button btnExport = new Button();

        TextBox infoBox = new TextBox();

        ContextMenuStrip menu = new ContextMenuStrip();

        string selectedProcessName = "";
        int selectedProcessId = 0;

        public Form1()
        {
            CreateInterface();
            LoadProcesses();
        }

        private void CreateInterface()
        {
            Text = "Laboratorka 18";
            Width = 1300;
            Height = 800;
            StartPosition = FormStartPosition.CenterScreen;
            Font = new Font("Segoe UI", 10);

            processList.Location = new Point(10, 10);
            processList.Size = new Size(700, 650);
            processList.View = View.Details;
            processList.FullRowSelect = true;
            processList.GridLines = true;

            processList.Columns.Add("Process", 250);
            processList.Columns.Add("ID", 120);
            processList.Columns.Add("Memory", 200);

            processList.SelectedIndexChanged += ProcessList_SelectedIndexChanged;

            infoBox.Location = new Point(730, 10);
            infoBox.Size = new Size(540, 650);
            infoBox.Multiline = true;
            infoBox.ScrollBars = ScrollBars.Vertical;

            btnRefresh.Text = "Refresh";
            btnRefresh.Location = new Point(10, 670);
            btnRefresh.Size = new Size(150, 45);
            btnRefresh.Click += BtnRefresh_Click;

            btnExport.Text = "Export TXT";
            btnExport.Location = new Point(180, 670);
            btnExport.Size = new Size(150, 45);
            btnExport.Click += BtnExport_Click;

            ToolStripMenuItem infoItem = new ToolStripMenuItem("Process Info");
            ToolStripMenuItem killItem = new ToolStripMenuItem("Kill Process");
            ToolStripMenuItem threadItem = new ToolStripMenuItem("Threads");
            ToolStripMenuItem moduleItem = new ToolStripMenuItem("Modules");

            infoItem.Click += InfoItem_Click;
            killItem.Click += KillItem_Click;
            threadItem.Click += ThreadItem_Click;
            moduleItem.Click += ModuleItem_Click;

            menu.Items.Add(infoItem);
            menu.Items.Add(killItem);
            menu.Items.Add(threadItem);
            menu.Items.Add(moduleItem);

            processList.ContextMenuStrip = menu;

            Controls.Add(processList);
            Controls.Add(infoBox);
            Controls.Add(btnRefresh);
            Controls.Add(btnExport);
        }

        private void LoadProcesses()
        {
            processList.Items.Clear();

            foreach (Process process in Process.GetProcesses())
            {
                try
                {
                    ListViewItem item = new ListViewItem(process.ProcessName);

                    item.SubItems.Add(process.Id.ToString());
                    item.SubItems.Add((process.WorkingSet64 / 1024 / 1024) + " MB");

                    item.Tag = process;

                    processList.Items.Add(item);
                }
                catch
                {

                }
            }
        }

        private void ProcessList_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (processList.SelectedItems.Count == 0)
                return;

            Process process = (Process)processList.SelectedItems[0].Tag;

            selectedProcessName = process.ProcessName;
            selectedProcessId = process.Id;
        }

        private void BtnRefresh_Click(object sender, EventArgs e)
        {
            LoadProcesses();
        }

        private void BtnExport_Click(object sender, EventArgs e)
        {
            SaveFileDialog save = new SaveFileDialog();

            save.Filter = "Text File|*.txt";

            if (save.ShowDialog() == DialogResult.OK)
            {
                using (StreamWriter writer = new StreamWriter(save.FileName))
                {
                    foreach (ListViewItem item in processList.Items)
                    {
                        writer.WriteLine(
                            item.SubItems[0].Text + " | " +
                            item.SubItems[1].Text + " | " +
                            item.SubItems[2].Text
                        );
                    }
                }

                MessageBox.Show("Export Complete");
            }
        }

        private void InfoItem_Click(object sender, EventArgs e)
        {
            try
            {
                Process process = Process.GetProcessById(selectedProcessId);

                infoBox.Text =
                    "Name: " + process.ProcessName + Environment.NewLine +
                    "ID: " + process.Id + Environment.NewLine +
                    "Start Time: " + process.StartTime + Environment.NewLine +
                    "Memory: " + process.WorkingSet64 / 1024 / 1024 + " MB" + Environment.NewLine +
                    "Threads: " + process.Threads.Count + Environment.NewLine +
                    "Machine: " + process.MachineName + Environment.NewLine +
                    "Path: " + process.MainModule.FileName;
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void KillItem_Click(object sender, EventArgs e)
        {
            try
            {
                Process process = Process.GetProcessById(selectedProcessId);

                process.Kill();

                MessageBox.Show("Process Killed");

                LoadProcesses();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void ThreadItem_Click(object sender, EventArgs e)
        {
            try
            {
                Process process = Process.GetProcessById(selectedProcessId);

                infoBox.Clear();

                foreach (ProcessThread thread in process.Threads)
                {
                    infoBox.AppendText(
                        "Thread ID: " + thread.Id +
                        " | Priority: " + thread.PriorityLevel +
                        Environment.NewLine
                    );
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void ModuleItem_Click(object sender, EventArgs e)
        {
            try
            {
                Process process = Process.GetProcessById(selectedProcessId);

                infoBox.Clear();

                foreach (ProcessModule module in process.Modules)
                {
                    infoBox.AppendText(
                        module.ModuleName +
                        " | " +
                        module.FileName +
                        Environment.NewLine
                    );
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }
    }
}
