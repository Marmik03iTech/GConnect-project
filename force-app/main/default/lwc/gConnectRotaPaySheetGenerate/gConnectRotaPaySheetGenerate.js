import { LightningElement,api ,track} from 'lwc';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import getRotaAssignments from '@salesforce/apex/RotaPaySheetController.getRotaAssignments';
import validateUserPin from '@salesforce/apex/RotaPaySheetController.validateUserPin';
import createPaySheetRecords from '@salesforce/apex/RotaPaySheetController.createPaySheetRecords';
import USER_ID from '@salesforce/user/Id';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class GConnectRotaPaySheetGenerate extends LightningElement {
     
    userId = USER_ID;
    @api mainContractorId;
    @api weekStartDate;
    @api weekEndDate;
    @api endUserId;
    @api depotId;
    @track isLoading = false;
    @track rotaData = [];
    @track error;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track totalsArray = [];

    @track isConfirmModalOpen = false;
    @track pinCode = '';
    @track pinError = '';

    @track noDataMessage = null;
    @track negativeNetMessage = null;
    @track showTotalsTable = false;
    @track hasRotaData = false;
    @track negativeNetDataMessage = false; 
    @track error = null;
    @track isFutureWeek = false;

    
    get mainModalClass() {
        return this.isConfirmModalOpen ? 'blur-background' : '';
    }

    get headerTitle() {
        const start = this.weekStartDate ? this.weekStartDate : '';
        const end = this.weekEndDate ? this.weekEndDate : '';
        return `Paysheet — ${start} — ${end}`;
    }
    connectedCallback() {
         this.calculateWeekFlag();
         if (this.isFutureWeek) {
            console.warn('Skipping fetch — future week selected');
            this.noDataMessage = ' Paysheets cannot be generated for future weeks.';
            this.rotaData = [];
            this.totalsArray = [];
            return;
        }
         this.fetchRotaAssignments();

    }

    // calculateWeekFlag() {
    //     if (!this.weekStartDate || !this.weekEndDate) {
    //         console.error('Missing week dates');
    //         this.isFutureWeek = false;
    //         return;
    //     }

    //     const today = new Date();
    //     const start = new Date(this.weekStartDate);
    //     const end = new Date(this.weekEndDate);

    //     // Reset time to midnight to compare dates properly
    //     today.setHours(0, 0, 0, 0);
    //     start.setHours(0, 0, 0, 0);
    //     end.setHours(0, 0, 0, 0);

    //     // Determine if it's future week
    //     if (start > today) {
    //         this.isFutureWeek = true; // Future week
    //         this.hasRotaData = false;
    //     } else if (end < today) {
    //         this.isFutureWeek = false; // Past week
    //     } else {
    //         this.isFutureWeek = false; // Current week
    //     }

    //     console.log('isFutureWeek =>', this.isFutureWeek);
    // }
    calculateWeekFlag() {
        if (!this.weekStartDate || !this.weekEndDate) {
            console.error('Missing week dates');
            this.isFutureWeek = false;
            return;
        }

        const today = new Date();
        today.setHours(0, 0, 0, 0);

        let start, end;

        // Detect format: if contains '/', assume DD/MM/YYYY
        if (this.weekStartDate.includes('/')) {
            const [ddS, mmS, yyyyS] = this.weekStartDate.split('/').map(Number);
            const [ddE, mmE, yyyyE] = this.weekEndDate.split('/').map(Number);

            start = new Date(yyyyS, mmS - 1, ddS);
            end = new Date(yyyyE, mmE - 1, ddE);
        } else {
            // Assume YYYY-MM-DD format
            start = new Date(this.weekStartDate);
            end = new Date(this.weekEndDate);
        }

        // Reset time
        start.setHours(0, 0, 0, 0);
        end.setHours(0, 0, 0, 0);

        // Future week if start date is after today
        this.isFutureWeek = start > today;

        console.log('Today:', today);
        console.log('Week Start:', start);
        console.log('Week End:', end);
        console.log('isFutureWeek:', this.isFutureWeek);
    }



    get futureWeekMessage() {
        return this.isFutureWeek ? ' This is a future week.' : '';
    }

    convertToSalesforceDate(ddmmyyyy) {
        if (!ddmmyyyy) return null;

        const [dd, mm, yyyy] = ddmmyyyy.split('/');
        // Salesforce expects "YYYY-MM-DD"
        return `${yyyy}-${mm.padStart(2, '0')}-${dd.padStart(2, '0')}`;
    }
    

    get hasRotaData() {
        return this.rotaData && this.rotaData.length > 0;
    }
    get showTotalsTable() {
        return this.totalsArray && this.totalsArray.length > 0;
    }
    fetchRotaAssignments() {
        if (this.isFutureWeek) {
            console.warn('Fetch blocked: future week');
            this.noDataMessage = ' Paysheets cannot be generated for future weeks.';
            this.rotaData = [];
            this.totalsArray = [];
            return;
        }
        this.isLoading = true;

        getRotaAssignments({
            startWeek: this.convertToSalesforceDate(this.weekStartDate),
            endWeek: this.convertToSalesforceDate(this.weekEndDate),
            endUser: this.endUserId,
            depot: this.depotId,
            dsp: this.mainContractorId
        })
        .then(result => {
            const parsedResult = JSON.parse(result) || [];
            
            if (parsedResult.length === 0) {
                // Scenario 4: no data at all
                this.noDataMessage = 'No confirmed rota records or payment adjustments found for this week.';
                this.showTotalsTable = false;
                this.hasRotaData = false;
                this.rotaData = [];
                this.totalsArray = [];
            } else {
                this.noDataMessage = null;

                // Always build totals if something is returned
                console.log('parsedResult =>', parsedResult);
                
                this.totalsArray = this.buildTotalsArray(parsedResult);
                this.showTotalsTable = true;
                //this.showTotalsTable = true;
                 // 🧩 NEW LOGIC: Check if any net value < 0
                const hasNegativeNet = this.totalsArray.some(row => parseFloat(row.net) < 0);

                if (hasNegativeNet) {
                    this.negativeNetMessage = 'Paysheet cannot be generated because one or more drivers have a negative net total.';
                    this.negativeNetDataMessage = true;
                } else {
                    this.negativeNetDataMessage = false;
                    //this.negativeNetMessage = '';
                }

                // Detect if rota assignments exist (they have assignmentDate)
                const rotaRecords = parsedResult.filter(r => r.assignmentDate);

                if (rotaRecords.length > 0) {
                    // Scenario 1 + 3 → show breakdown
                    this.hasRotaData = rotaRecords.map(row => ({
                        ...row,
                        driverName: row.driverName || '-',
                        assignmentDate: row.assignmentDate || '-',
                        vehicle: row.vehicle || '-',
                        fuelCard: row.fuelCard || '-',
                        deviceNumber: row.deviceNumber || '-',
                        hours: row.hours || 0,
                        vanRate: row.vanRate != null ? Number(row.vanRate).toFixed(2) : '0.00',
                        rate: row.rate != null ? this.formatCurrency(row.rate) : '0.00',
                        gross: row.gross != null ? Number(row.gross).toFixed(2) : '0.00'
                    }));
                } else {
                    // Scenario 2 → totals only, no breakdown
                    this.hasRotaData = false;
                    this.rotaData = [];
                }
            }

            this.error = undefined;
        })
        .catch(error => {
            console.error('Error fetching rota data:', error);
            this.error = error;
            this.rotaData = [];
            this.totalsArray = [];
            this.noDataMessage = 'Something went wrong while fetching rota records.';
            this.showTotalsTable = false;
            this.hasRotaData = false;
        })
        .finally(() => {
            this.isLoading = false;
        });
    }


   
    
    buildTotalsArray(data) {
        const driverMap = new Map();

        data.forEach(row => {
            const grossValue = parseFloat(row.gross) || 0;
            console.log('row.vanRate-->', row.vanRate);
            
            if (!driverMap.has(row.driverId)) {
                driverMap.set(row.driverId, {
                    driver: row.driverName,
                    additionalPayment: row.additionalPayment > 0 ? row.additionalPayment : null,
                    additionalDeduction: row.additionalDeduction > 0 ? row.additionalDeduction : null,
					totalVat: row.vat + row.additionalPaymentVat,
                    vanRate: row.vanRate,
                    gross: grossValue // use gross instead of rate
                });
            } else {
                let entry = driverMap.get(row.driverId);

                // Net total keeps adding gross values
                entry.gross = (parseFloat(entry.gross) || 0) + grossValue;			
				entry.totalVat = entry.totalVat +  row.vat;

                // Keep Additional Payment only once
                if (!entry.additionalPayment && row.additionalPayment > 0) {
                    entry.additionalPayment = row.additionalPayment;
                }

                // Keep Additional Deduction only once
                if (!entry.additionalDeduction && row.additionalDeduction > 0) {
                    entry.additionalDeduction = row.additionalDeduction;
                }

                driverMap.set(row.driverId, entry);
            }
        });

        return Array.from(driverMap.values()).map(d => {
            const gross = parseFloat(d.gross) || 0;
            const additionalPayment = d.additionalPayment != null ? parseFloat(d.additionalPayment) : 0;
            const additionalDeduction = d.additionalDeduction != null ? parseFloat(d.additionalDeduction) : 0;
			const totalVat = d.totalVat != null ? parseFloat(d.totalVat) : 0;
            const vanRate = parseFloat(d.vanRate) || 0;
            //const net = (gross + additionalPayment + totalVat) - (additionalDeduction + vanRate);
            const net = (gross + additionalPayment ) - (additionalDeduction + vanRate);

            return {
                driver: d.driver,
                additionalPayment: additionalPayment.toFixed(2),
                additionalDeduction: additionalDeduction.toFixed(2),
				totalVat : totalVat.toFixed(2),
                gross: gross.toFixed(2),
                net: net.toFixed(2),
                vanRate: vanRate.toFixed(2),
                netStyle: net < 0 ? 'color: red; font-weight: bold;' : ''     
            };
        });
    }
// buildTotalsArray(data) {
//     const driverMap = new Map();
//     const driverDaySet = new Map(); // Track unique driver+day for van rate

//     data.forEach(row => {
//         const driverKey = row.driverId;
//         const dateKey = row.assignmentDate;
//         const grossValue = Number(row.gross) || 0;
//         const vatValue = Number(row.vat) || 0;
//         const additionalPayment = Number(row.additionalPayment) || 0;
//         const additionalPaymentVat = Number(row.additionalPaymentVat) || 0;
//         const additionalDeduction = Number(row.additionalDeduction) || 0;
//         const vanRate = Number(row.vanRate) || 0;

//         // Initialize driver entry
//         if (!driverMap.has(driverKey)) {
//             driverMap.set(driverKey, {
//                 driver: row.driverName || '',
//                 gross: grossValue,
//                 totalVat: vatValue + additionalPaymentVat,
//                 additionalPayment: additionalPayment,
//                 additionalDeduction: additionalDeduction,
//                 vanRateSum: 0
//             });
//         } else {
//             const entry = driverMap.get(driverKey);
//             entry.gross += grossValue;
//             entry.totalVat += vatValue + additionalPaymentVat;
//             entry.additionalPayment += additionalPayment;
//             entry.additionalDeduction += additionalDeduction;
//         }

//         // Track unique days for van rate
//         if (!driverDaySet.has(driverKey)) driverDaySet.set(driverKey, new Set());
//         const daySet = driverDaySet.get(driverKey);

//         if (!daySet.has(dateKey) && vanRate > 0) {
//             const entry = driverMap.get(driverKey);
//             entry.vanRateSum += vanRate;
//             daySet.add(dateKey);
//         }
//     });

//     // Convert map to array and calculate net
//     return Array.from(driverMap.values()).map(entry => {
//         const gross = entry.gross;
//         const additionalPayment = entry.additionalPayment;
//         const additionalDeduction = entry.additionalDeduction;
//         const totalVat = entry.totalVat;
//         const vanRate = entry.vanRateSum;

//         const net = gross + additionalPayment + totalVat - (additionalDeduction + vanRate);

//         return {
//             driver: entry.driver,
//             gross: gross.toFixed(2),
//             additionalPayment: additionalPayment.toFixed(2),
//             additionalDeduction: additionalDeduction.toFixed(2),
//             totalVat: totalVat.toFixed(2),
//             vanRate: vanRate.toFixed(2),
//             net: net.toFixed(2)
//         };
//     });
// }



    formatCurrency(value) {
        return parseFloat(value).toFixed(2);
    }

    closeModal() {
        this.dispatchEvent(new CustomEvent('close'));
    }

    cancelModal() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }
    
    openConfirmModal() {
        this.isConfirmModalOpen = true;
    }

    closeConfirmModal() {
        this.isConfirmModalOpen = false;
        this.pinCode = '';
        this.pinError = '';
    }

    handlePinChange(event) {
        const value = event.target.value;
        // allow only numbers
        if (/^\d{0,4}$/.test(value)) {
            this.pinCode = value;
            this.pinError = '';
        } else {
            this.pinError = 'Only numbers allowed';
        }
    }
    allowOnlyNumbers(event) {
        const charCode = event.which ? event.which : event.keyCode;
        // Only allow 0–9
        if (charCode < 48 || charCode > 57) {
            event.preventDefault();
        }
    }

    allowOnlyNumbersOnPaste(event) {
        let pasteData = (event.clipboardData || window.clipboardData).getData('text');
        if (!/^\d+$/.test(pasteData)) {
            event.preventDefault();
        }
    }

    async handleConfirmSave() {
        
        try {
            if (this.pinCode.length !== 4) {
                this.pinError = 'PIN must be exactly 4 digits';
                return;
            }
            this.isLoading = true;

            // Call Apex to validate
            const isValid = await validateUserPin({
                userId: this.userId,  
                pin: this.pinCode
            });

            if (isValid) {
                
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'PIN verified successfully!',
                        variant: 'success'
                    })
                );
                this.isConfirmModalOpen = false;
                await this.insertPaySheetRecords();
                this.dispatchEvent(new CustomEvent('close'));
            } else {
                this.pinError = 'Invalid PIN. Please try again.';
            }
        } catch (error) {
            console.error('Error validating PIN:', error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || error.message || 'Unexpected error',
                    variant: 'error'
                })
            );
        } finally {
            this.isLoading = false; 
        }
    }


    async insertPaySheetRecords() {
        try {
            const response = await createPaySheetRecords({
                mainContractorId: this.mainContractorId,
                weekStartDate: this.convertToSalesforceDate(this.weekStartDate),
                weekEndDate: this.convertToSalesforceDate(this.weekEndDate),  
                endUserId: this.endUserId,
                depotId: this.depotId 
            });
            console.log('Response from Apex:', response);
            this.isLoading = false;
        } catch (error) {
            console.error('Error creating pay sheet:', error);
        }
    }
    
    
}