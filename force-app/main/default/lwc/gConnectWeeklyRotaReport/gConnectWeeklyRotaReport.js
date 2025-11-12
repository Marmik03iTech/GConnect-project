import { LightningElement, api, track } from 'lwc';
import sendWeeklyRotaReportCsv from '@salesforce/apex/RotaAssignmentController.sendWeeklyRotaReportCsv';
import getWeeklyAssignments from '@salesforce/apex/RotaAssignmentController.getWeeklyAssignments';

export default class GConnectWeeklyRotaReport extends LightningElement {
  // ----- inputs from parent -----
  //@api rotaRecordList = [];   
  @api mainContractorId;      
  @api weekStartDate;         
  @api weekEndDate;  
  @api endUserId;
  @api depotId;

  @api driverDetails = [];    

  // ----- derived / UI -----
  @track rotaRecordList = [];  
  @track weekStartIso = '';   // 'YYYY-MM-DD'
  @track weekEndIso   = '';
  @track driverCount = 0;
  @track assignmentCount = 0;

  ran = false; // so we only generate once
  

    // connectedCallback() {
    //   console.log('[WeeklyRotaReport] props ->', {
    //     rotaRecordList: this.rotaRecordList,
    //     mainContractorId: this.mainContractorId,
    //     weekStartDate: this.weekStartDate,
    //     weekEndDate: this.weekEndDate,
    //     driverDetails: this.driverDetails,
    //     endUserId : this.endUserId,
    //     depotId : this.depotId
    //   });

    //   this.driverCount = (this.driverDetails || []).length;
    //   this.assignmentCount = (this.rotaRecordList || []).length;

    //   // 2) normalize dates right away
    //   this.weekStartIso = this.dateFormate(this.weekStartDate);
    //   this.weekEndIso   = this.dateFormate(this.weekEndDate);

    //   // eslint-disable-next-line no-console
    //   console.log('[WeeklyRotaReport] week iso ->', this.weekStartIso, this.weekEndIso);
    // }

      async connectedCallback() {
          console.log('[WeeklyRotaReport] props ->', {
          rotaRecordList: this.rotaRecordList,
          mainContractorId: this.mainContractorId,
          weekStartDate: this.weekStartDate,
          weekEndDate: this.weekEndDate,
          driverDetails: this.driverDetails,
          endUserId : this.endUserId,
          depotId : this.depotId
        });
        const driverIds = (this.driverDetails || [])
          .map(d => d.Id || d.Id)
          .filter(Boolean);

        const startDateObj = this.convertToDateObj(this.weekStartDate);
        const endDateObj   = this.convertToDateObj(this.weekEndDate);

        this.weekStartIso = this.fmtIso(startDateObj);
        this.weekEndIso   = this.fmtIso(endDateObj);

        try {
            const response = await getWeeklyAssignments({
                mainContractorId: this.mainContractorId,
                endUserId: this.endUserId,
                depotId: this.depotId,
                driverIds,
                weekStartDate: this.weekStartIso,
                weekEndDate: this.weekEndIso,
                pageSize: 0,
                offsetSize: 0
            });

            this.rotaRecordList = response || [];
            this.assignmentCount = this.rotaRecordList.length;
            console.log('[WeeklyRotaReport] rotaRecordList ->', this.rotaRecordList);
            // if (this.rotaRecordList.length && this.driverDetails.length) {
            //     await this.generateCsvAndSendEmail();  // <-- triggers CSV download + Apex
            // }
            // Always download CSV, even if empty
            await this.generateCsvAndSendEmail();

        } catch (error) {
            console.error('Error fetching assignments:', error);
        }
    }

      async generateCsvAndSendEmail() {
          const csv = this.buildCsv();
          const name = `Weekly_ROTA_${this.weekStartIso}_to_${this.weekEndIso}.csv`;

          this.download(csv, name);

          try {
              await sendWeeklyRotaReportCsv({
                  mainContractorId: this.mainContractorId,
                  weekStartIso: this.weekStartIso,
                  weekEndIso: this.weekEndIso,
                  csv,
                  fileName: name
              });
              console.log('[WeeklyRotaReport] Email queued successfully');
          } catch (e) {
              console.error('[WeeklyRotaReport] Apex send failed', e);
          } finally {
              this.dispatchEvent(new CustomEvent('close'));
          }
      }

      convertToDateObj(dateStr) {
          // dateStr = "14/09/2025" TO "Sun Sep 07 2025 00:00:00 GMT+0530 (India Standard Time)"
          const [day, month, year] = dateStr.split('/').map(Number);
          return new Date(year, month - 1, day);
      }

    

    // ---------------- core CSV build ----------------
    buildCsv() {
      // 1) 7 days of the open week (inclusive)
      const days = this.daysBetween(this.weekStartIso, this.weekEndIso);
      const MONTHS_ABBR = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

      // 2) index assignments by `${Driver__c}|${Date__c}` for O(1) lookups
      // const hasAssignment = new Set(
      //   (this.rotaRecordList || [])
      //     .filter(r => r.Driver__c && r.Date__c)
      //     .map(r => `${r.Driver__c}|${r.Date__c}`)
      // );
      // 2) index assignments by `${Driver__c}|${Date__c}` for O(1) lookups
      const assignmentMap = new Map();
      (this.rotaRecordList || []).forEach(r => {
          // FILTER by End User and Depot
          if (r.End_User__c === this.endUserId && r.Depot__c === this.depotId) {
              if (r.Driver__c && r.Date__c) {
                  const key = `${r.Driver__c}|${r.Date__c}`;
                  assignmentMap.set(key, r.Stand_By__c || false); // store Stand_By__c
              }
          }
      });



      // 3) header rows
      const titleDate = this.pretty(this.weekStartIso);
      const titleEnd  = this.pretty(this.weekEndIso);
      const rows = [
        ['Weekly ROTA'],
        ['Week Start', titleDate],
        ['Week End',   titleEnd],
        //['Generated',  new Date().toLocaleString()],
        ['Generated', new Date().toLocaleDateString('en-GB', { 
            day: '2-digit', 
            month: '2-digit', 
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit',
            hour12: true
        })],

        [] // blank line
      ];

      // Header: "Driver Name", then day numbers
      const header = ['Driver Name', ...days.map(d => `${d.d} ${MONTHS_ABBR[d.m]}`)];

      rows.push(header);

      // 4) body: one row per driver
      for (const driver of (this.driverDetails || [])) {
        const accountId = driver.Account_ID__c || driver.Gconnect_Account__c; // Driver__c in assignments
        const name = driver.Driver_Name__c || driver.Gconnect_Account__r?.Name || '';

        // const vals = days.map(day => {
        //   const key = `${accountId}|${day.iso}`;
        //   return hasAssignment.has(key) ? 'IN' : 'OUT';
        // });
         const vals = days.map(day => {
            const key = `${accountId}|${day.iso}`;
            const hasAssignment = assignmentMap.has(key);
            const standBy = assignmentMap.get(key) === true;
            return (hasAssignment || standBy) ? 'IN' : 'OUT';
        });

        rows.push([name, ...vals]);
      }

      // 5) CSV string
      return rows.map(r => r.map(this.csvEscape).join(',')).join('\r\n');
    }

    // ---------------- helpers ----------------
    dateFormate(input) {
      if (!input) return '';
      if (input instanceof Date) return this.fmtIso(input);

      const s = String(input);

      // 'YYYY-MM-DD'
      if (/^\d{4}-\d{2}-\d{2}$/.test(s)) return s;

      // 'DD/MM/YYYY'
      const m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})$/.exec(s);
      if (m) {
        const d = new Date(Number(m[3]), Number(m[2]) - 1, Number(m[1]));
        return this.fmtIso(d);
      }

      // fallback: try Date parse
      const d = new Date(s);
      if (!isNaN(d)) return this.fmtIso(d);

      return '';
    }

    fmtIso(d) {
      const y = d.getFullYear();
      const m = String(d.getMonth() + 1).padStart(2, '0');
      const day = String(d.getDate()).padStart(2, '0');
      return `${y}-${m}-${day}`;
    }

    pretty(iso) {
      const [Y, M, D] = iso.split('-').map(n => parseInt(n, 10));
      const dt = new Date(Y, M - 1, D);
      return dt.toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' });
    }

    daysBetween(startIso, endIso) {
      const [Ys, Ms, Ds] = startIso.split('-').map(n => parseInt(n, 10));
      const [Ye, Me, De] = endIso.split('-').map(n => parseInt(n, 10));
      const start = new Date(Ys, Ms - 1, Ds);
      const end   = new Date(Ye, Me - 1, De);

      const out = [];
      for (let d = new Date(start); d <= end; d.setDate(d.getDate() + 1)) {
        out.push({
          iso: this.fmtIso(d),
          d: d.getDate(),
          m: d.getMonth()
        });
      }
      return out;
    }

    csvEscape(v) {
      const s = v == null ? '' : String(v);
      return /[",\r\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
    }

    // gConnectWeeklyRotaReport.js
    download(csv, filename = 'Weekly_ROTA.csv') {
      // BOM so Excel opens UTF-8 correctly
      const payload = '\uFEFF' + (csv || '');

      // 1) Legacy IE
      if (window.navigator && window.navigator.msSaveBlob) {
          try {
          const blob = new Blob([payload], { type: 'application/octet-stream' });
          window.navigator.msSaveBlob(blob, filename);
          return;
          } catch (e) { /* continue */ }
      }

      // 2) Blob + objectURL with generic type (csv can be blocked by CSP)
      try {
          const blob = new Blob([payload], { type: 'application/octet-stream' });
          const url = (window.URL || window.webkitURL).createObjectURL(blob);
          this.clickDownload(url, filename);
          setTimeout(() => (window.URL || window.webkitURL).revokeObjectURL(url), 0);
          return;
      } catch (e) { /* continue */ }

      // 3) data: URL text/plain
      try {
          const href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(payload);
          this.clickDownload(href, filename);
          return;
      } catch (e) { /* continue */ }

      // 4) data: URL octet-stream (base64)
      const b64 = btoa(unescape(encodeURIComponent(payload)));
      const href = 'data:application/octet-stream;base64,' + b64;
      this.clickDownload(href, filename);
    }

    clickDownload(href, filename) {
      const a = document.createElement('a');
      a.href = href;
      a.setAttribute('download', filename);
      a.style.display = 'none';
      a.target = '_self';

      // Prefer appending inside the component (Locker-safe)
      const host = this.template.querySelector('.download-anchor-host');
      if (host) {
          host.appendChild(a);
          a.click();
          a.remove();
          return;
      }

      // Fallback (usually fine in Experience Cloud too)
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
    }


}