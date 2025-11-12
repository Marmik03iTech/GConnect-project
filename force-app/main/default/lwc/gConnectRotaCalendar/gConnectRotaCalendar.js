import {
    LightningElement,
    track
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getMainContractorId from '@salesforce/apex/RotaAssignmentController.getMainContractorId';
import getROTAFilterOptions from '@salesforce/apex/RotaAssignmentController.getROTAFilterOptions';
import getMCandSCDetailsPage from '@salesforce/apex/RotaAssignmentController.getMCandSCDetailsPage';
import searchVehiclesByVin from '@salesforce/apex/RotaAssignmentController.searchVehiclesByVin';
import searchRoutes from '@salesforce/apex/RotaAssignmentController.searchRoutes';
import getWeeklyAssignments from '@salesforce/apex/RotaAssignmentController.getWeeklyAssignments';
import getWeeklyStandByDrivers from '@salesforce/apex/RotaAssignmentController.getWeeklyStandByDrivers';
import getDriverAvailabilityForDrivers from '@salesforce/apex/DriverAvailabilityController.getDriverAvailabilityForDrivers';
import saveOrUpdateRotaAssignment from '@salesforce/apex/RotaAssignmentController.saveOrUpdateRotaAssignment';
import saveDriverStandBy from '@salesforce/apex/RotaAssignmentController.saveDriverStandBy';
import confirmRotaAssignment from '@salesforce/apex/RotaAssignmentController.confirmRotaAssignment';
import confirmAssignmentsForDay from '@salesforce/apex/RotaAssignmentController.confirmAssignmentsForDay';
import deleteRotaAssignment from '@salesforce/apex/RotaAssignmentController.deleteRotaAssignment';
import confirmWeekForDriver from '@salesforce/apex/RotaAssignmentController.confirmWeekForDriver';
import getPaymentsForDrivers from '@salesforce/apex/RotaAssignmentController.getPaymentsForDrivers';
import deletePaymentAdjustment from '@salesforce/apex/RotaAssignmentController.deletePaymentAdjustment';
import getDriverDateWiseConflicts from '@salesforce/apex/RotaAssignmentController.getDriverDateWiseConflicts';

export default class GConnectRotaCalendar extends LightningElement {
    filteredStatusList = ['Engaged'];
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;

    /* ---------- constants ---------- */
    WEEKS_LIMIT = 16;
    DAYS_IN_WEEK = 7;

    /* ---------- filters ---------- */

    @track mcAccountId;
    @track mcAccountName;

    @track selectedEndUser = null;
    @track selectedDepot = null;
    @track selectedVehicle = null;
    @track selectedRoute = null;
    @track endUserOptions = [];
    @track depotOptions = [];
    @track vehicleOptions = [];
    @track routeOptions = [];
    @track cells = [];


    /* ---------- Week nav ---------- */
    @track currentWeekStartDate;
    @track currentWeekEndDate;
    @track anchorWeekStart = this.startOfWeek(new Date());
    @track currentWeekStart = new Date(this.anchorWeekStart);
    @track minWeekStart = this.addDays(this.anchorWeekStart, -this.WEEKS_LIMIT * this.DAYS_IN_WEEK);
    @track maxWeekStart = this.addDays(this.anchorWeekStart, this.WEEKS_LIMIT * this.DAYS_IN_WEEK);


    /* ---------- Payment Modal -------- */
    @track openAdditionalpaymentModal = false;
    @track openWeeklyReportModal = false;
    @track openPaysheetModal = false;
    @track isLoading = false;
    @track selectedDriverId = null;
    @track selectedPaymentType = null;
    @track selectedPaymentRecord = null;

    /* ---------- Grid / data ---------- */
    @track rotaAssignmentList = [];
    @track originalData = [];
    @track drivers = [];
    @track rows = [];
    @track visibleRows = [];
    @track headers = [];

    @track accountToAppId = new Map();
    @track driverToAccountId = new Map();
    @track pageSize = 10;
    @track nextOffset = 0;
    @track hasMore = true;
    @track isFetching = false;

    /* ---------- Modal ---------- */
    @track isROTAInputModalOpen = false;
    @track modalTitle;
    @track rotaInputForm = {};

    @track showVehicleMenu = false;
    @track showRouteMenu = false;
    @track vehicleSearchKey = '';
    @track routeSearchKey = '';
    @track filteredRouteOptions = [];
    @track filteredVehicleOptions = [];


    @track modalEndUserOptions = [];
    @track modalDepotOptions = [];

    @track isFuelCard = false;
    @track isDeviceAllocated = false;
    // @track isSegmentSpinner = false;
    @track assignments = {};
    @track modalCtx = {
        driverId: '',
        driverName: '',
        dateStr: '',
        segmentIndex: null
    };
    @track noDriversFound = false;
    // ----- Route lookup filter-----
    routeLoading = false;
    _routeBlurTimer = null;
    _debouncedRouteFetch = null;

    // vehicle lookup state
    vehicleLoading = false;
    _vehDebounce = null;
    _vehBlurTimer = null;

    typingTimer;          
    debounceDelay = 700;   // adjust delay (300–500ms works best)
    lastSearchValue = '';  // store last searched string
    isInputDisabled = false;

    /* getter Methods -------------------------------------------------------------------------------*/
    get weekLabel() {
        const end = new Date(this.currentWeekStart);
        end.setDate(end.getDate() + 6);
        this.currentWeekStartDate = this.formatDate(this.currentWeekStart);
        this.currentWeekEndDate = this.formatDate(end);
        return `Week: ${this.currentWeekStart.toDateString()} — ${end.toDateString()}`;
    }

    get monthLabel() {
        return this.currentWeekStart.toLocaleDateString(undefined, {
            month: 'long',
            year: 'numeric'
        });
    }

    get isPrevWeekDisabled() {
        return this.compareDates(this.currentWeekStart, this.minWeekStart) <= 0;
    }
    get isNextWeekDisabled() {
        return this.compareDates(this.currentWeekStart, this.maxWeekStart) >= 0;
    }

    /* ---------- Lifecycle  Events----------------------------------------------------------------- */
    connectedCallback() {

        const style = document.createElement('style');
        style.innerText = `
                    
                .inputbold lightning-input label {
                    font-weight: bold !important;
                      color:var(--color-primary) !important;
                    font-size: 13px !important;
                } 
                .inputbold lightning-combobox label {
                    font-weight: bold !important;
                      color:var(--color-primary) !important;
                    font-size: 13px !important;
                }   
                .inputbold lightning-datetimepicker legend {
                    font-weight: bold !important;
                      color:var(--color-primary) !important;
                    font-size: 13px !important;
                }
                .inputbold lightning-textarea label {
                    font-weight: bold !important;
                      color:var(--color-primary) !important;
                    font-size: 13px !important;
                }
                .create_rota_btn .slds-form-element lightning-input label {
                    color:var(--color-primary) !important;
                }

            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);


        getMainContractorId({
                userId: USER_ID
            })
            .then(result => {
                this.mcAccountId = result.MCAccountId;
                this.mcAccountName = result.MCAccountName;
                if (this.mcAccountId != null) {
                    this.getFilterOptions();
                }
            })
            .catch(e => console.error('init failed', e));

    }

    renderedCallback() {
        if (this._io || this._scrollHandler) return;
        const scroller = this.template.querySelector('[data-scroller]');
        const sentinel = this.template.querySelector('[data-sentinel]');
        if (scroller && sentinel) this.setupInfinite(scroller, sentinel);
    }

    disconnectedCallback() {
        if (this._io) {
            try {
                this._io.disconnect();
            } catch (e) {}
            this._io = null;
        }
        const scroller = this.template.querySelector('[data-scroller]');
        if (this._scrollHandler && scroller) {
            scroller.removeEventListener('scroll', this._scrollHandler);
            this._scrollHandler = null;
        }
    }
    /* ------- event Methods  -------------------------------------------------------------------------*/


    // handleFilterChange(event) {
    //     const fieldName = event.target.name;
    //     const value = event.detail.value;
    //     if (fieldName === 'endUser') {
    //         this.selectedEndUser = value;
    //         this.selectedDepot = null;
    //     } else if (fieldName === 'depot') {
    //         this.selectedDepot = value;
    //         this.handleSearch();
    //     }
    // }
     handleFilterChange(event) {
        const fieldName = event.target.name;
        const value = event.detail.value;

        if (fieldName === 'endUser') {
            this.selectedEndUser = value;
            this.selectedDepot = null;
            this.searchedDriver = '';
            this.lastSearchValue = '';
        } else if (fieldName === 'depot') {
            this.selectedDepot = value;
            this.searchedDriver = '';
            this.lastSearchValue = '';
            this.handleSearch();           
        } else if (fieldName === 'driver') {
            //  Validation — must have both End User and Depot
            if (!this.selectedEndUser || !this.selectedDepot) {
                this.showToastMessage(
                    'Select Filters',
                    'Please select both End User and Depot before searching by Driver.',
                    'warning'
                );
                return; 
            }
            this.searchedDriver = value?.trim() || '';
            clearTimeout(this.typingTimer);

            // Set new timer — only run search after delay
            this.typingTimer = setTimeout(() => {
                // only fetch if input actually changed
                if (this.lastSearchValue !== this.searchedDriver) {
                    this.lastSearchValue = this.searchedDriver;
                    this.handleDriverSearch(); 
                }
            }, this.debounceDelay);
        }
    }
    async handleDriverSearch() {
        this.resetStateForNewSearch();
        this.isLoading = true;
        this.isInputDisabled = true;
        await this.fetchCurrentWeeksData();
        this.isLoading = false;
        this.isInputDisabled = false;
    }
    

    callAdditionalPayment(driverId, paymentType) {
        console.log('paymentType : ',paymentType);
        this.selectedDriverId = driverId;
        console.log('this.selectedDriverId : ',this.selectedDriverId);
        this.selectedPaymentType = paymentType;
        this.selectedPaymentRecord = null;
        this.openAdditionalpaymentModal = true;
        // Promise.resolve().then(() => {
        //     console.log('this.selectedPaymentType : ',this.selectedPaymentType);
        //     this.openAdditionalpaymentModal = true;
        // });
    }

    handleCloseModal() {
        this.openAdditionalpaymentModal = false;
        this.selectedDriverId = null;
        this.selectedPaymentType = null;
        this.openWeeklyReportModal = false;
        this.openPaysheetModal = false;
        this.handleSearch();
    }

    handleCloseModalpaymentModal() {
        this.openAdditionalpaymentModal = false;
        this.selectedDriverId = null;
        this.selectedPaymentType = null;
        this.openWeeklyReportModal = false;
        this.openPaysheetModal = false;     
    }

    handleCancelPaySheetModal() {
        this.openPaysheetModal = false;
    }

      handleCancelAdditionalModal(){
        //this.openAdditionalPaymentModal = false;
        this.openAdditionalpaymentModal = false ; 
    }

    handleSearch() {

        if (!this.selectedEndUser || !this.selectedDepot) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.isLoading = true;
        this.resetStateForNewSearch();
        this.generateHeaders();
        this.fetchCurrentWeeksData();
    }

    //-------------------- Header Button START ------------------------------------------------//

    handleWeeklyReport() {
        if (this.selectedEndUser == null || this.selectedDepot == null) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.openWeeklyReportModal = true;
    }

    handleGeneratePaysheet() {
        if (this.selectedEndUser == null || this.selectedDepot == null) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.openPaysheetModal = true;
    }


    async handlePrevWeek() {
        if (this.isPrevWeekDisabled) return;
        if (this.selectedEndUser == null || this.selectedDepot == null) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.currentWeekStartDate = this.fmtDate(this.addDays(this.formatDatetoSF(this.currentWeekStartDate), -this.DAYS_IN_WEEK), false);
        this.currentWeekEndDate = this.fmtDate(this.addDays(this.formatDatetoSF(this.currentWeekEndDate), -this.DAYS_IN_WEEK), false);
        this.currentWeekStart = this.clampToBounds(this.addDays(this.currentWeekStart, -this.DAYS_IN_WEEK));
        this.resetStateForNewSearch();
        this.isLoading = true;
        this.fetchCurrentWeeksData();
    }
    async handleNextWeek() {
        if (this.isNextWeekDisabled) return;
        if (this.selectedEndUser == null || this.selectedDepot == null) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.currentWeekStartDate = this.fmtDate(this.addDays(this.formatDatetoSF(this.currentWeekStartDate), this.DAYS_IN_WEEK), false);
        this.currentWeekEndDate = this.fmtDate(this.addDays(this.formatDatetoSF(this.currentWeekEndDate), this.DAYS_IN_WEEK), false);
        this.currentWeekStart = this.clampToBounds(this.addDays(this.currentWeekStart, this.DAYS_IN_WEEK));
        this.resetStateForNewSearch();
        this.isLoading = true;
        this.fetchCurrentWeeksData();
    }
    async handleCurrentWeek() {
        if (this.selectedEndUser == null || this.selectedDepot == null) {
            this.showToastMessage('Select filters', 'Please select both End User and Depot.', 'warning');
            return;
        }
        this.currentWeekStart = this.clampToBounds(new Date(this.anchorWeekStart));
        this.currentWeekStartDate = this.formatDate(this.currentWeekStart);
        const end = new Date(this.currentWeekStart);
        end.setDate(end.getDate() + 6);
        this.currentWeekEndDate = this.formatDate(end);
        this.resetStateForNewSearch();
        this.isLoading = true;
        this.fetchCurrentWeeksData();

    }

    //-------------------- Header Button END ------------------------------------------------//

    handleCellClick(event) {
        const cellEl = event.target.closest('[data-date]');
        if (!cellEl) return;
        const driverName = cellEl.dataset.driver;
        const driverId = cellEl.dataset['driverId'];
        console.log('driverId-->', driverId);

        const dateStr = cellEl.dataset.date;
        this.isFuelCard = false;
        this.isDeviceAllocated = false;
        this.createInputROTAForm(driverId, driverName, dateStr, null);
    }

    handleStandBy(event) {
        const cellEl = event.target.closest('[data-date]');
        let fieldValue = event.target.checked;
        if (!cellEl) return;
        const driverName = cellEl.dataset.driver;
        const driverId = cellEl.dataset['driverId'];
        const dateStr = cellEl.dataset.date;

        const key = `${driverId}|${dateStr}`;
        this.updateStandBy(fieldValue, driverId, dateStr, key);
        // this.isSegmentSpinner= true;
    }

    // handleVehicleSelect(event) {
    //     const value = event.currentTarget.dataset.value;
    //     const selected = this.vehicleOptions.find(opt => opt.value === value);
    //     if (selected) {
    //         this.rotaInputForm.vehicleReg = selected.label;
    //         this.rotaInputForm.vehicleRegId = selected.value;
    //     }
    //     this.showVehicleMenu = false;
    // }

    // handleRouteSelect(event) {
    //     const value = event.currentTarget.dataset.value;
    //     const selected = this.routeOptions.find(opt => opt.value === value);
    //     if (selected) {
    //         this.rotaInputForm.routeCode = selected.label;
    //         this.rotaInputForm.routeCodeId = selected.value;
    //     }
    //     this.showRouteMenu = false;
    // }

    handleInputChange(event) {
        const fieldName = event.target.name;
        let fieldValue;
        if (event.target.type === 'checkbox') {
            fieldValue = event.target.checked;
        } else {
            fieldValue = event.target.value ? event.target.value.trim() : '';
        }

        if (fieldName === 'vehicleReg') {
            if (fieldValue != null && fieldValue != undefined && fieldValue != '') {
                this.filteredVehicleOptions = this.vehicleOptions.filter(opt =>
                    opt.label.toLowerCase().includes(fieldValue.toLowerCase())
                );
                this.showVehicleMenu = this.filteredVehicleOptions.length > 0;
            } else {
                this.filteredVehicleOptions = this.vehicleOptions;
                this.showVehicleMenu = false;
            }
        }
        if (fieldName === 'routeCode') {
            if (fieldValue != null && fieldValue != undefined && fieldValue != '') {
                this.filteredRouteOptions = this.routeOptions.filter(opt =>
                    opt.label.toLowerCase().includes(fieldValue.toLowerCase())
                );
                this.showRouteMenu = this.filteredRouteOptions.length > 0;
            } else {
                this.filteredRouteOptions = this.routeOptions;
                this.showRouteMenu = false;
            }
        }
        if (fieldName === 'fuelCard') {
            this.isFuelCard = fieldValue;
        }
        if (fieldName === 'deviceAllocated') {
            this.isDeviceAllocated = fieldValue;
        }
        this.rotaInputForm[fieldName] = fieldValue;

    }

    closeModal() {
        this.isROTAInputModalOpen = false;
        this.showRouteMenu = false;
        this.showVehicleMenu = false;
    }

    validateSegmentForm() {
        // Map field API names to user-friendly labels
        const fieldLabels = {
            vehicleReg: 'Vehicle',
            routeCode: 'Route',
            endUser: 'End User',
            depot: 'Depot',
            startTime: 'Start Time',
            //endTime: 'End Time',
            fuelLast4: 'Fuel Card Number',
            deviceNumber: 'Device Number'
        };

        // Always required fields
        let requiredFields = [ 'routeCode' ];//vehicleReg

        if (this.rotaInputForm.fuelCard) {
            requiredFields.push('fuelLast4');
        }
        if (this.rotaInputForm.deviceAllocated) {
            requiredFields.push('deviceNumber');
        }


        const missingFields = requiredFields.filter(
            field => !this.rotaInputForm[field] || this.rotaInputForm[field].toString().trim() === ''
        );

        if (missingFields.length > 0) {
            const friendlyNames = missingFields.map(f => fieldLabels[f] || f);
            this.showToastMessage('Missing Fields', `Please fill required fields: ${friendlyNames.join(', ')}`, 'warning');
            this.isLoading = false;
            return false;
        }

        // Optional: validate start < end time
        // if (this.rotaInputForm.startTime && this.rotaInputForm.endTime) {
        //     if (this.rotaInputForm.startTime >= this.rotaInputForm.endTime) {
        //         this.showToastMessage('Validation Error', 'Start Time must be earlier than End Time.', 'warning');
        //         return false;
        //     }
        // }
        if (this.rotaInputForm.startTime && this.rotaInputForm.endTime) {
            if (this.rotaInputForm.startTime === this.rotaInputForm.endTime) {
                this.showToastMessage('Validation Error', 'Start Time and End Time cannot be the same.', 'warning');
                this.isLoading = false;
                return false;
            }
            if (this.rotaInputForm.startTime > this.rotaInputForm.endTime) {
                this.showToastMessage('Validation Error', 'Start Time must be earlier than End Time.', 'warning');
                this.isLoading = false;
                return false;
            }
        }


        if (this.rotaInputForm.fuelLast4) {
            const fuelCardPattern = /^F-[A-Z0-9]{4}$/;
            if (!fuelCardPattern.test(this.rotaInputForm.fuelLast4)) {
                this.showToastMessage('Validation Error', 'Please enter a valid Fuel Card Number (Format: F-XXXX, where X = 4 letters/digits).', 'warning');
                this.isLoading = false;
                return false;
            }
        }

        if (this.rotaInputForm.vehicleReg && !this.rotaInputForm.vehicleRegId) {
            this.showToastMessage('Validation Error', 'Please select a valid Vehicle from the list.', 'warning');
            this.isLoading = false;
            return false;
        }

        if (this.rotaInputForm.routeCode && !this.rotaInputForm.routeCodeId) {
            this.showToastMessage('Validation Error', 'Please select a valid Route from the list.', 'warning');
            this.isLoading = false;
            return false;
        }

        return true;
    }



    handleSegActionClick(event) {
        event.stopPropagation();
        const btn = event.currentTarget;
        const action = btn.dataset.action; // 'edit-seg' | 'confirm-seg'
        const driverId = btn.dataset.driverId;
        const dateStr = btn.dataset.date;
        const driverName = btn.dataset.driver;
        const idx = Number(btn.dataset.segIndex);
        console.log('action, driverId, dateStr, idx-->', action, driverId, dateStr, idx);

        if (action === 'edit-seg') {
            this.createInputROTAForm(driverId, driverName, dateStr, idx);
            return;
        }

        if (action === 'confirm-seg') {
            const key = `${driverId}|${dateStr}`;
            const pack = this.assignments[key];
            if (!pack || !pack.segments || !pack.segments[idx]) return;

            const seg = pack.segments[idx];
            if (!seg.assignmentId) {
                console.warn('No backend Id on segment');
                return;
            }

            try {
                confirmRotaAssignment({
                        assignmentId: seg.assignmentId
                    })
                    .then(result => {
                        if (result.error) {
                            console.error(result.message);
                            this.showToastMessage('Error', 'Could not confirm segment ' + result.message, 'error');
                        } else if (result.warning) {
                            this.showToastMessage('Missing Field', result.message, 'warning');
                        } else {
                            // reflect in UI
                            const next = pack.segments.map((segment, index) => index === idx ? {
                                ...segment,
                                showConfirmButton: false,
                                status: 'Confirmed',
                                cssStyle: `background: var(--Confirmed-bg); border: 1px solid var(--Confirmed-border);`
                            } : segment);
                            this.assignments = {
                                ...this.assignments,
                                [key]: {
                                    segments: next
                                }
                            };
                            this.paintCell(driverId, dateStr, next);
                            this.showToastMessage('Success', 'Segment confirmed successfully.', 'success');
                        }
                    })
                    .catch(error => {
                        console.error('Error calling confirmRotaAssignment:', error);
                    });


            } catch (error) {
                console.error('confirmRotaAssignment failed', error);
                this.showToastMessage('Error', 'Could not confirm segment.', 'error');
            }
        }
    }

    async handleDeleteSegment() {
        this.isLoading = true;
        const {
            driverId,
            dateStr,
            segIndex
        } = this.modalCtx || {};

        if (!driverId || !dateStr || segIndex == null) {
            this.closeModal();
            return;
        }
        console.log('handleDeleteSegment driverId, dateStr, segIndex-->', driverId, dateStr, segIndex);

        const assignmentKey = `${driverId}|${dateStr}`;
        const segments = this.assignments[assignmentKey]?.segments || [];
        const segment = segments[segIndex];
        if (!segment) {
            this.closeModal();
            return;
        }
        try {
            if (segment.assignmentId) {
                await deleteRotaAssignment({
                    assignmentId: segment.assignmentId
                });
                this.showToastMessage('Success', 'Assignment deleted successfully.', 'success');
            }
            const updatedSegments = segments.filter((element, index) => {
                return index !== segIndex;
            });
            this.assignments = {
                ...this.assignments,
                [assignmentKey]: {
                    segments: updatedSegments
                }
            };

            this.paintCell(driverId, dateStr, updatedSegments);
        } catch (error) {
            console.error('Failed to delete the segment ::', error);
        } finally {
            this.closeModal();
            this.isLoading = false;
        }
    }

    async handleConfirmDay(event) {

        const dateStr = event.currentTarget?.dataset?.date;
        if (!dateStr) return;

        const driverAccountIds = (this.drivers || [])
            .map(driver => driver.accountId)
            .filter(Boolean);
        const driverApplicationIds = (this.drivers || [])
            .map(driver => driver.id)
            .filter(Boolean);
        if (!driverApplicationIds.length) return;

        try {
            const result = await confirmAssignmentsForDay({
                driverApplicationIds,
                driverApplicationIds,
                dateConfirm: dateStr,
                mainContractorId: this.mcAccountId,
                depotId: this.selectedDepot
            });
            if (result.success) {

                const statusMap = {};
                const vehicleStatusMap = {};
                console.log('result.updatedRecords-->', result.updatedRecords);

                if (result.updatedRecords && Array.isArray(result.updatedRecords)) {
                    result.updatedRecords.forEach(rec => {
                        statusMap[rec.Id] = rec.Status;
                        vehicleStatusMap[rec.Id] = rec.vehicleFleetStatus;
                    });
                }
                console.log('statusMap-->', statusMap);
                
                this.confirmDayUI(dateStr, statusMap, vehicleStatusMap);
                this.showToastMessage('Success', result.message, 'success');
            } else {
                this.showToastMessage('Confirmation Error', result.message, 'error');
            }
        } catch (error) {
            console.error('Error calling confirmAssignmentsForDay:', error);
            this.showToastMessage('Error', 'Could not confirm assignments for the day.', 'error');
        }
    };

    async confirmWeek(appId) {
        try {

            const driver = this.drivers.find(d => d.id === appId);
            // const driverAccountId = driver?.accountId;
            // const driverApplicationId = driver?.Id;
            console.log('appId-->', appId);
            if (!appId) {
                this.showToastMessage('Missing Account', 'No Account Id found for this driver; cannot confirm week.', 'error');
                return;
            }

            const startDate = this.weekStartIso;
            const endDate = this.weekEndIso;


            const result = await confirmWeekForDriver({
                driverApplicationId: appId,
                startDate,
                endDate,
                mainContractorId: this.mcAccountId,
                depotId: this.selectedDepot
            });
            if (result.success) {
                const statusMap = {};
                const vehicleStatusMap = {};
                if (result.updatedRecords && Array.isArray(result.updatedRecords)) {
                    result.updatedRecords.forEach(rec => {
                        statusMap[rec.Id] = rec.Status;
                        vehicleStatusMap[rec.Id] = rec.vehicleFleetStatus;
                    });
                }

                const row = this.visibleRows.find(r => r.key === appId);
                if (row) {
                    for (const cell of row.cells) {
                        const cellDate = cell.date;
                        if (cellDate >= startDate && cellDate <= endDate) {
                            const key = `${appId}|${cellDate}`;
                            const pack = this.assignments[key];

                            if (pack?.segments?.length) {

                                const updatedSegment = pack.segments.map(segment => {
                                    const segStatus = statusMap[segment.assignmentId?.trim()] || 'Confirmed';
                                    const vehicleStatus = vehicleStatusMap[segment.assignmentId?.trim()] || 'Available';
                                    return {
                                        ...segment,
                                        showConfirmButton: false,
                                        status: segStatus,
                                        cssStyle: (() => {
                                            if (vehicleStatus === 'Unavailable') {
                                                return 'background: var(--VehExp-bg); border: 1px solid var(--VehExp-border);'; //  vehicle unavailable
                                            } else {
                                                return `background: var(--${segStatus}-bg); border: 1px solid var(--${segStatus}-border);`;
                                            }
                                        })()
                                    };
                                });
                                this.assignments = {
                                    ...this.assignments,
                                    [key]: {
                                        segments: updatedSegment
                                    }
                                };
                                this.paintCell(appId, cellDate, updatedSegment); // this will set cell to 
                            }
                        }
                    }
                }
                this.showToastMessage('Week Confirmed', result.message, 'success');
            } else {
                this.showToastMessage('Confirmation Error', result.message, 'error');
            }
        } catch (error) {
            console.error('confirmWeekForDriver failed', error);
            this.showToastMessage('Error', 'Could not confirm week.', 'error');
        }
    }

    async saveDay() {
        this.isLoading = true;
        const {
            driverId,
            driverName,
            dateStr,
            segIndex
        } = this.modalCtx;
        if (!driverId || !dateStr) {
            this.closeModal();
            return;
        }

        if (!this.validateSegmentForm()) {
            return; // stop save if validation fails
        }
        console.log('saving day for :: ', driverId, dateStr);

        this.rotaInputForm['mainContractorId'] = this.mcAccountId;
        this.rotaInputForm['weekStartDate'] = this.currentWeekStartDate;
        this.rotaInputForm['weekEndDate'] = this.currentWeekEndDate;
        this.rotaInputForm['driverId'] = driverId;
        this.rotaInputForm['rotaDate'] = dateStr;
        this.rotaInputForm['depot'] = this.selectedDepot;
        this.rotaInputForm['endUser'] = this.selectedEndUser;

        console.log('JSON.stringify(this.rotaInputForm)-->', JSON.stringify(this.rotaInputForm));

        try {
            const result = await saveOrUpdateRotaAssignment({
                rotaInputForm: JSON.stringify(this.rotaInputForm)
            });
            if (result.error) {
                this.showToastMessage('Process Error', result.error, 'error');
            } else if (result.validError) {
                this.showToastMessage('Validation Error ', result.validError, 'warning');
            } else {
                console.log('saveOrUpdateRotaAssignment result-->', result);
                console.log('this.rotaInputForm-->', this.rotaInputForm);
                this.rotaInputForm['assignmentId'] = result.rotaId;
                this.rotaInputForm['assignmentName'] = result.rotaName;
                this.rotaInputForm['status'] = result.status;
                this.populateForm(result);

                const key = `${driverId}|${dateStr}`;
                const existing = this.assignments[key]?.segments || [];

                const seg = {

                    driverId: this.rotaInputForm.driverId,
                    mainContractorId: this.mcAccountId,
                    weekStartDate: this.rotaInputForm.weekStartDate,
                    weekEndDate: this.rotaInputForm.weekEndDate,
                    rotaDate: this.rotaInputForm.rotaDate,
                    assignmentId: this.rotaInputForm.assignmentId,
                    vehicleReg: this.rotaInputForm.vehicleReg,
                    vehicleName: this.rotaInputForm.vehicleName,
                    vehicleRegId: this.rotaInputForm.vehicleRegId,
                    vehicleFleetStatus: this.rotaInputForm.vehicleFleetStatus,
                    routeCode: this.rotaInputForm.routeCode,
                    routeCodeId: this.rotaInputForm.routeCodeId,
                    endUser: this.selectedEndUser,
                    depot: this.selectedDepot,
                    fuelCard: this.rotaInputForm.fuelCard,
                    fuelLast4: this.rotaInputForm.fuelLast4,
                    deviceAllocated: this.rotaInputForm.deviceAllocated,
                    deviceNumber: this.rotaInputForm.deviceNumber,
                    startTime: this.convertToApexTimeFormat(this.rotaInputForm.startTime),
                    endTime: this.convertToApexTimeFormat(this.rotaInputForm.endTime),
                    status: this.rotaInputForm.status,
                    //showConfirmButton: this.rotaInputForm.paid ? false : this.rotaInputForm.status === 'Planned' && (this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus === 'Available') ? true : false,
                    showConfirmButton: this.rotaInputForm.paid ? false : this.rotaInputForm.status == 'Planned' ? true : false,
                    showEditButton: this.rotaInputForm.status === 'Paid' ? false : true,
                    isVehicleAvaliable: this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus != 'Unavailable' ? true : false,
                    driverAvailable: true,
                    reasonUnavailable: '',
                    standby: this.rotaInputForm.standby || false,
                    paid: this.rotaInputForm.paid || false,
                    editDisabled: this.rotaInputForm.status === 'Paid' ? true : false,
                    confirmedDisabled: this.rotaInputForm.status === 'Planned' ? false : true,
                    cssStyle: (() => {
                        if (this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus === 'Unavailable') {
                            return 'background: var(--VehExp-bg); border: 1px solid var(--VehExp-border);'; //  vehicle unavailable
                        } else {
                            return `background: var(--${this.rotaInputForm.status}-bg); border: 1px solid var(--${this.rotaInputForm.status}-border);`;
                        }
                    })()

                };
                console.log('seg-->', seg);
                const next = [...existing, seg];
                this.assignments = {
                    ...this.assignments,
                    [key]: {
                        segments: next
                    }
                };
                this.paintCell(driverId, dateStr, next);
                this.showToastMessage('Success', 'Rota assignment saved.', 'success');

                this.closeModal();
            }
        } catch (ex) {
            // eslint-disable-next-line no-console
            console.error('saveOrUpdateRotaAssignment (insert) failed', e);
            this.showToastMessage('Error', 'Could not save assignment.', 'error');
        }  finally {
            this.isLoading = false; // 🔹 Always hide loader at the end
        }
    }

    async updateStandBy(standbyValue, driverId, dateStr, segIndex) {
        if (!driverId || !dateStr || segIndex == null) {
            this.closeModal();
            return;
        }

        let startWeekDate = this.formatDatetoSF(this.currentWeekStartDate);
        let endWeekDate = this.formatDatetoSF(this.currentWeekEndDate);

        let driverAccountIds = this.driverToAccountId.get(driverId);
        const existing = this.assignments[segIndex]?.segments || [];

        const oldSegAssignId = existing.length > 0 ? existing[0].assignmentId : null;

        const rowIndex = this.visibleRows.find(r => r.key === driverId);
        if (rowIndex !== -1) {
            const targetKey = `${driverId}-${dateStr}`;
            this.visibleRows = this.visibleRows.map(row => {
                if (row.key !== driverId) return row;
                const newCells = row.cells.map(c =>
                    c.key === targetKey ? {
                        ...c,
                        //hasSegments: c.segments.length > 0,
                        hasSegments: (c.segments || []).filter(seg => seg.standby === false).length > 0 ? true : false,
                        showCreateROTABtn: c.actionable && standbyValue == false ? true : false,
                        stnadByValue: standbyValue,
                        showStandByDriver: (c.segments || []).filter(seg => seg.standby === false).length > 0 ? false : true,
                        isSegmentSpinner: true,
                        segmentStyleClass: standbyValue ? 'segment_cell_standby' : c.actionable ? 'segment_cell' : 'segment_cell_unavailable'
                    } : c
                );
                return {
                    ...row,
                    cells: newCells,
                    canAddDeduction: newCells.some(c =>
                        (c.segments || []).some(seg => seg.status === 'Confirmed')
                    )
                };

            });
        }
        console.log('oldSegAssignId-->', oldSegAssignId);
        console.log('standbyValue-->', standbyValue);
        if (oldSegAssignId == null && standbyValue) {

            const updateOrCreateROTAForm = {
                standby: standbyValue,
                driverId: driverId,
                mainContractorId: this.mcAccountId,
                weekStartDate: this.currentWeekStartDate,
                weekEndDate: this.currentWeekEndDate,
                rotaDate: dateStr,
                depot: this.selectedDepot,
                endUser: this.selectedEndUser
            }
            const result = await saveDriverStandBy({
                rotaInputForm: JSON.stringify(updateOrCreateROTAForm)
            });

            if (result.error) {
                this.showToastMessage('Process Error', result.error, 'error');
            } else {
                await this.fetchAndApplyAssignments([driverId], startWeekDate, endWeekDate);
                if (rowIndex !== -1) {
                    const targetKey = `${driverId}-${dateStr}`;
                    this.visibleRows = this.visibleRows.map(row => {
                        if (row.key !== driverId) return row;
                        const newCells = row.cells.map(c =>
                            c.key === targetKey ? {
                                ...c,
                                isSegmentSpinner: false
                            } : c
                        );
                        return {
                            ...row,
                            cells: newCells
                        };

                    });
                }
                this.showToastMessage('Success', 'Driver assigned to stand by successfully.', 'success');
            }
        } else {

            console.log('START deleteRotaAssignment');
            await deleteRotaAssignment({
                assignmentId: oldSegAssignId
            });
            console.log('FINISH deleteRotaAssignment');
            console.log('START fetchAndApplyAssignments');
            await this.fetchAndApplyAssignments([driverId], startWeekDate, endWeekDate);
            console.log('FINISH fetchAndApplyAssignments');
            if (rowIndex !== -1) {
                const targetKey = `${driverId}-${dateStr}`;
                this.visibleRows = this.visibleRows.map(row => {
                    if (row.key !== driverId) return row;
                    console.log('row-->', row);
                    const newCells = row.cells.map(c =>
                        c.key === targetKey ? {
                            ...c,
                            isSegmentSpinner: false
                        } : c
                    );
                    return {
                        ...row,
                        cells: newCells
                    };

                });

            }
            Object.keys(this.assignments).forEach(key => {
                const segments = this.assignments[key]?.segments || [];
                if (segments.some(seg => seg.assignmentId === oldSegAssignId)) {
                    this.assignments[key].segments = segments.filter(
                        seg => seg.assignmentId !== oldSegAssignId
                    );
                }
            });
            this.showToastMessage('Success', 'Driver removed from stand by.', 'success');
        }


    }



    async updateSaveDay() {
        this.isLoading = true;
        const {
            driverId,
            driverName,
            dateStr,
            segIndex
        } = this.modalCtx || {};
        if (!driverId || !dateStr || segIndex == null) {
            this.closeModal();
            return;
        }

        if (!this.validateSegmentForm()) {
            return; // stop save if validation fails
        }

        const key = `${driverId}|${dateStr}`;
        const existing = this.assignments[key]?.segments || [];
        const oldSeg = existing[segIndex];
        if (!oldSeg) {
            this.closeModal();
            return;
        }

        this.rotaInputForm['mainContractorId'] = this.mcAccountId;
        this.rotaInputForm['weekStartDate'] = this.currentWeekStartDate;
        this.rotaInputForm['weekEndDate'] = this.currentWeekEndDate;
        this.rotaInputForm['driverId'] = driverId;
        this.rotaInputForm['rotaDate'] = dateStr;
        this.rotaInputForm['depot'] = this.selectedDepot;
        this.rotaInputForm['endUser'] = this.selectedEndUser;

        // Merge: prefer form value, fall back to old segment value
        const merged = {
            vehicleRegId: this.rotaInputForm.vehicleRegId || oldSeg.vehicleRegId,
            vehicleReg: this.rotaInputForm.vehicleReg || oldSeg.vehicleReg,
            vehicleName: this.rotaInputForm.vehicleName || oldSeg.vehicleName,
            routeCode: this.rotaInputForm.routeCode || oldSeg.routeCode,
            routeCodeId: this.rotaInputForm.routeCodeId || oldSeg.routeCodeId,
            fuelCard: this.rotaInputForm.fuelCard,
            fuelLast4: this.rotaInputForm.fuelLast4 || oldSeg.fuelLast4,
            deviceAllocated: this.rotaInputForm.deviceAllocated,
            deviceNumber: this.rotaInputForm.deviceNumber || oldSeg.deviceNumber,
            startTime: this.rotaInputForm.startTime || oldSeg.startTime,
            endTime: this.rotaInputForm.endTime || oldSeg.endTime,
            endUser: this.selectedEndUser || oldSeg.endUser,
            depot: this.selectedDepot || oldSeg.depot
        };

        const updatedROTAForm = {
            assignmentId: oldSeg.assignmentId,
            driverId: this.rotaInputForm.driverId,
            mainContractorId: this.rotaInputForm.mainContractorId,
            weekStartDate: this.rotaInputForm.weekStartDate,
            weekEndDate: this.rotaInputForm.weekEndDate,
            rotaDate: this.rotaInputForm.rotaDate,
            vehicleReg: merged.vehicleReg,
            vehicleName: merged.vehicleName,
            vehicleRegId: merged.vehicleRegId,
            routeCode: merged.routeCode,
            routeCodeId: merged.routeCodeId,
            endUser: merged.endUser,
            depot: merged.depot,
            fuelCard: merged.fuelCard,
            fuelLast4: merged.fuelLast4,
            deviceAllocated: merged.deviceAllocated,
            deviceNumber: merged.deviceNumber,
            startTime: merged.startTime,
            endTime: merged.endTime
        };

        try {
            const result = await saveOrUpdateRotaAssignment({
                rotaInputForm: JSON.stringify(updatedROTAForm)
            });
            if (result.error) {
                this.showToastMessage('Process Error', result.error, 'error');
            } else {

                this.rotaInputForm['assignmentId'] = result.rotaId;
                this.rotaInputForm['assignmentName'] = result.rotaName;
                this.rotaInputForm['status'] = result.status;
                this.populateForm(result);
                const updatedSeg = {

                    driverId: this.rotaInputForm.driverId,
                    mainContractorId: this.mcAccountId,
                    weekStartDate: this.rotaInputForm.weekStartDate,
                    weekEndDate: this.rotaInputForm.weekEndDate,
                    rotaDate: this.rotaInputForm.rotaDate,
                    assignmentId: this.rotaInputForm.assignmentId,
                    vehicleReg: this.rotaInputForm.vehicleReg,
                    vehicleName: this.rotaInputForm.vehicleName,
                    vehicleRegId: this.rotaInputForm.vehicleRegId,
                    routeCode: this.rotaInputForm.routeCode,
                    routeCodeId: this.rotaInputForm.routeCodeId,
                    endUser: this.selectedEndUser,
                    depot: this.selectedDepot,
                    fuelCard: this.rotaInputForm.fuelCard,
                    fuelLast4: this.rotaInputForm.fuelLast4,
                    deviceAllocated: this.rotaInputForm.deviceAllocated,
                    deviceNumber: this.rotaInputForm.deviceNumber,
                    startTime: this.convertToApexTimeFormat(this.rotaInputForm.startTime),
                    endTime: this.convertToApexTimeFormat(this.rotaInputForm.endTime),
                    status: this.rotaInputForm.status,
                    //showConfirmButton: this.rotaInputForm.paid ? false : this.rotaInputForm.status == 'Planned' && (this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus == 'Available') ? true : false,
                    showConfirmButton: this.rotaInputForm.paid ? false : this.rotaInputForm.status == 'Planned' ? true : false,
                    showEditButton: this.rotaInputForm.status === 'Paid' ? false : true,
                    driverAvailable: true,
                    reasonUnavailable: '',
                    isVehicleAvaliable: this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus != 'Unavailable' ? true : false,
                    standby: this.rotaInputForm.standby || false,
                    paid: this.rotaInputForm.paid || false,
                    editDisabled: this.rotaInputForm.status === 'Paid' ? true : false,
                    confirmedDisabled: this.rotaInputForm.status === 'Planned' ? false : true,
                    cssStyle: (() => {
                        if (this.rotaInputForm.vehicleRegId != null && this.rotaInputForm.vehicleFleetStatus === 'Unavailable') {
                            return 'background: var(--VehExp-bg); border: 1px solid var(--VehExp-border);'; //  vehicle unavailable
                        } else {
                            return `background: var(--${this.rotaInputForm.status}-bg); border: 1px solid var(--${this.rotaInputForm.status}-border);`;
                        }
                    })()
                };
                console.log('updatedSeg-->', updatedSeg);

                if (updatedSeg.fuelCard) {
                    this.isFuelCard = true;
                } else {
                    this.isFuelCard = false;
                }
                if (updatedSeg.deviceAllocated) {
                    this.isDeviceAllocated = true;
                } else {
                    this.isDeviceAllocated = false;
                }
                const next = existing.map((s, i) => i === segIndex ? updatedSeg : s);
                this.assignments = {
                    ...this.assignments,
                    [key]: {
                        segments: next
                    }
                };
                this.paintCell(driverId, dateStr, next);
                this.showToastMessage('Success', 'Rota assignment updated.', 'success');
                this.closeModal();
            }

        } catch (e) {
            console.error('[updateSaveDay] saveOrUpdateRotaAssignment failed', e);
            this.showToastMessage('Error', 'Could not update assignment.', 'error');
        }  finally {
            this.isLoading = false; // 🔹 Always hide loader at the end
        }
    }


    /* ----  Custom Methods  -------------------------------------------------------------------------- */


    getFilterOptions() {
        getROTAFilterOptions({
                mainContractorId: this.mcAccountId,
                scStatusList: this.scStatusList
            })
            .then(result => {

                this.endUserOptions = result.endUsers || [];
                this.depotOptions = result.depots || [];

            })
            .catch(error => {
                this.endUserOptions = [];
                this.depotOptions = []
                this.routeOptions = [];
                this.vehicleOptions = [];
                console.error('Error fetching filter options:', error);
            });
    }

    async fetchCurrentWeeksData() {
        await this.fetchNextPage(true);
        this.isLoading = false;
    }

    async fetchNextPage(isFirstPage = false) {
        if (this.isFetching || (!this.hasMore && !isFirst)) return;
        this.isFetching = true;
        try {
            let startWeekDate = this.formatDatetoSF(this.currentWeekStartDate);
            let endWeekDate = this.formatDatetoSF(this.currentWeekEndDate);
            const response = await getMCandSCDetailsPage({
                mainContractorId: this.mcAccountId,
                scStatusList: this.filteredStatusList,
                pageSize: this.pageSize,
                offsetSize: this.nextOffset,
                endUserFilter: this.selectedEndUser,
                depotFilter: this.selectedDepot,
                driverFilter: this.searchedDriver
            });

            const fetchedRecords = response?.records || [];
            this.originalData = [...this.originalData, ...fetchedRecords];

            // Handle "no drivers" case
            if (isFirstPage) {
                this.noDriversFound = (fetchedRecords.length === 0);
            }

            const mappedDrivers = fetchedRecords.map(driverRecord => ({
                id: driverRecord.Id,
                name: driverRecord.Driver_Name__c ||
                    `${driverRecord.First_Name__c || ''} ${driverRecord.Last_Name__c || ''}`.trim(),
                client: driverRecord.Client_Name__c,
                accountId: driverRecord.Gconnect_Account__c // Account Id used by Driver__c
            }));
            this.drivers = [...this.drivers, ...mappedDrivers];

            mappedDrivers.forEach(driver => {
                if (driver.accountId) {
                    this.accountToAppId.set(driver.accountId, driver.id);
                    this.driverToAccountId.set(driver.id, driver.accountId);
                }
                this.driverOptions
            });

            const driverAccountIds = mappedDrivers.map(driver => driver.accountId).filter(Boolean);
            const driverApplicationIds = mappedDrivers.map(driver => driver.id).filter(Boolean);
            let availabilityMap = {};
            await getDriverAvailabilityForDrivers({
                    mainContractorId: this.mcAccountId,
                    driverApplicationIds: driverApplicationIds
                })
                .then(result => {
                    availabilityMap = result;
                })
                .catch(error => {
                    console.error('Error fetching availability:', error);
                });

            let standByMap = {};
            await getWeeklyStandByDrivers({
                    mainContractorId: this.mcAccountId,
                    endUserId: this.selectedEndUser,
                    depotId: this.selectedDepot,
                    driverIds: driverApplicationIds,
                    weekStartDate: startWeekDate,
                    weekEndDate: endWeekDate,
                    pageSize: this.pageSize,
                    offsetSize: this.nextOffset
                })
                .then(result => {
                    let standByDriverList = result;
                    console.log('standByDriverList-->', standByDriverList);

                    standByDriverList.forEach(item => {
                        if (!standByMap[item.Application__c]) {
                            standByMap[item.Application__c] = []; // initialize array by application
                        }
                        standByMap[item.Application__c].push({
                            Id: item.Id,
                            Name: item.Name,
                            Driver__c: item.Application__c,
                            Date__c: item.Date__c,
                            Stand_By__c: item.Stand_By__c
                        });
                    });
                })
                .catch(error => {
                    console.error('Error fetching Stand By Drivers :', error);
                });

            console.log('standByMap-->', standByMap);

            let paymentsMap = {};
            if (driverApplicationIds.length > 0) {
                await getPaymentsForDrivers({
                        mainContractorId: this.mcAccountId,
                        depotId: this.selectedDepot,
                        endUserId: this.selectedEndUser,
                        startDate: startWeekDate,
                        endDate: endWeekDate,
                        driverIds: driverApplicationIds
                    })
                    .then(result => {
                        // Map payments by driverId for easy use in rows
                        result.forEach(paymentData => {
                            if (!paymentsMap[paymentData.Application__c]) {
                                paymentsMap[paymentData.Application__c] = [];
                            }

                            // Format Amount__c → always 2 decimals
                            if (paymentData.Amount__c !== undefined && paymentData.Amount__c !== null) {
                                paymentData.AdditionalPaymentAmount = parseFloat(paymentData.Amount__c).toFixed(2);
                            } else {
                                paymentData.AdditionalPaymentAmount = "0.00";
                            }
                            if (paymentData.Paid__c) {
                                paymentData.showEditButton = false;
                                paymentData.showDeleteButton = false;
                            } else {
                                paymentData.showEditButton = true;
                                paymentData.showDeleteButton = true;
                            }
                            setTimeout(() => {
                                paymentData.paySegStyle = paymentData.Paid__c ?
                                    'background: var(--Paid-bg);border: 1px solid var(--Paid-border);' // Paid → blue
                                    :
                                    'background: var(--Confirmed-bg);border: 1px solid var(--Confirmed-border);'; // Not paid → green

                                paymentsMap[paymentData.Application__c].push(paymentData);
                            }, 100);

                        });
                        console.log('paymentsMap -->', paymentsMap);
                    })
                    .catch(error => {
                        console.error('Error fetching payments:', error);
                    });
            }

            const conflictMap = await getDriverDateWiseConflicts({
                weekStartDate: startWeekDate, // Date or String 'yyyy-MM-dd'
                weekEndDate: endWeekDate, // Date or String 'yyyy-MM-dd'
                mainContractorId: this.mcAccountId,
                driverIds: driverApplicationIds, // Array of Ids
                depotId: this.selectedDepot,
                endUserId: this.selectedEndUser
            });

            const generatedRows = await this.buildRowsForDrivers(mappedDrivers, availabilityMap, standByMap, paymentsMap, conflictMap);
            console.log('generatedRows-->', JSON.stringify(generatedRows));

            this.visibleRows = [...this.visibleRows, ...generatedRows];
            await this.fetchAndApplyAssignments(driverApplicationIds, startWeekDate, endWeekDate);

            this.nextOffset = response?.nextOffset ?? (this.nextOffset + fetchedRecords.length);
            this.hasMore = !!response?.hasMore && fetchedRecords.length > 0;

            if (isFirstPage) {
                this.generateHeaders();
            }
        } catch (e) {
            console.error('fetchNextPage failed', e);
            this.hasMore = false;
        } finally {
            this.isFetching = false;
        }
        ////console.log('Method Finished ');
    }

    async handleRefreshPayments(event) {
        console.log('handleRefreshPayments called with:', JSON.stringify(event.detail));
        const driverId = event.detail?.driverId;
        if (!driverId) {
            console.warn('No driverId in refreshpayments event');
            return;
        }

        try {
            const rowsCopy = JSON.parse(JSON.stringify(this.visibleRows));
            console.log('visibleRows',this.visibleRows);
            rowsCopy.forEach(row => {
                if (row.key === driverId) {
                    console.log('.............');
                    row.isPaymentSpinner = true;
                    if (row.payments) {
                        row.payments.forEach(p => p.isPaymentSpinner = true);
                    }
                }
            });
            this.visibleRows = rowsCopy;

            const startWeekDate = this.formatDatetoSF(this.currentWeekStartDate);
            const endWeekDate = this.formatDatetoSF(this.currentWeekEndDate);
            const result = await getPaymentsForDrivers({
                mainContractorId: this.mcAccountId,
                depotId: this.selectedDepot,
                endUserId: this.selectedEndUser,
                startDate: startWeekDate,
                endDate: endWeekDate,
                driverIds: [driverId]
            });
            console.log('Payments result:', JSON.stringify(result));

            const updatedPayments = (result || []).map(p => ({
                ...p,
                AdditionalPaymentAmount: parseFloat(p.Amount__c || 0).toFixed(2),
                showEditButton: !p.Paid__c,
                showDeleteButton: !p.Paid__c,
                paySegStyle: p.Paid__c
                    ? 'background: var(--Paid-bg);border: 1px solid var(--Paid-border);'
                    : 'background: var(--Confirmed-bg);border: 1px solid var(--Confirmed-border);',
                isPaymentSpinner: false
            }));
            const updatedRows = JSON.parse(JSON.stringify(this.visibleRows));
            updatedRows.forEach(row => {
                if (row.key === driverId) {
                    row.payments = updatedPayments;
                    row.isPaymentSpinner = false;
                }
                // re-attach handlers after clone
                row.confirmHandler      = () => this.confirmWeek(row.key);
                row.addPayHandler       = () => this.callAdditionalPayment(row.key, 'Additional Payment');
                row.addDeductionHandler = () => this.callAdditionalPayment(row.key, 'Additional Deduction');
            });
            this.visibleRows = updatedRows;

        } catch (error) {
            console.error('Error refreshing payments:', error);
            this.showToastMessage('Error', 'Unable to refresh payments.', 'error');

            const errorRows = JSON.parse(JSON.stringify(this.visibleRows));
            errorRows.forEach(row => {
                if (row.key === driverId) {
                    row.isPaymentSpinner = false;
                    if (row.payments) {
                        row.payments.forEach(p => p.isPaymentSpinner = false);
                    }
                    // re-attach handlers after clone
                    row.confirmHandler      = () => this.confirmWeek(row.key);
                    row.addPayHandler       = () => this.callAdditionalPayment(row.key, 'Additional Payment');
                    row.addDeductionHandler = () => this.callAdditionalPayment(row.key, 'Additional Deduction');
                }
            });
            this.visibleRows = errorRows;
        } finally {
            this.openAdditionalpaymentModal = false;
        }
    }

    // --------------------------------- Header & Rows Generation --------------------------------------------
    generateHeaders() {
        const headers = [];
        // Simple way to compare: ISO string "YYYY-MM-DD"
        const todayIso = this.fmtDate(new Date(), true);
        // Driver column
        headers.push({
            key: 'driver-col',
            label: 'Driver',
            isDriver: true,
            class: 'colhead'
        });

        const weekStartDate = this.convertToDateObj(this.currentWeekStartDate);
        ////console.log('weekStartDate-->', weekStartDate);

        // 7 days
        for (let i = 0; i < 7; i++) {
            const day = this.addDays(weekStartDate, i);
            const iso = this.fmtDate(day, true);
            const isToday = iso === todayIso;

            headers.push({
                key: `day-${i}`,
                label: day.toLocaleDateString(undefined, {
                    day: 'numeric',
                    month: 'short'
                }),
                dow: day.toLocaleDateString(undefined, {
                    weekday: 'short'
                }),
                date: iso,
                isDay: true,
                isToday,
                class: `colhead${isToday ? ' today' : ''}`
            });
        }

        // Week actions
        headers.push({
            key: 'week-actions',
            label: 'Week Actions',
            isAction: true,
            class: 'colhead'
        });
        // Payments
        headers.push({
            key: 'payments',
            label: 'Payments',
            isPayment: true,
            class: 'colhead'
        });

        this.headers = headers;
    }


    async buildRowsForDrivers(driversSubset, availabilityMap, standByMap, paymentsMap, conflictMap) {
        console.log('paymentsMap1-->', paymentsMap);

        return driversSubset.map(driver => {
            const cells = [];
            for (let i = 0; i < 7; i++) {
                const date = this.addDays(this.currentWeekStart, i);
                const dateStr = this.fmtDate(date, true);
                let actionable = true;
                let unavailableType = null;
                let unavailableReason = null;
                const driverAvailList = availabilityMap[driver.id] || [];
                const matchingAvailability = driverAvailList.find(av => {
                    return dateStr >= av.From_Date__c && dateStr <= av.To_Date__c;
                });
                if (matchingAvailability && matchingAvailability.Status__c != null) {
                    actionable = false;
                    unavailableType = matchingAvailability.Status__c;
                    unavailableReason = matchingAvailability.Reason__c || 'Driver not available';
                }
                const driverAvailable = true;
                const standByDriverList = standByMap[driver.id] || [];

                const standByDriver = standByDriverList.find(stb => {
                    return dateStr == stb.Date__c;
                });
                const isStandByDriver = standByDriver != null;
                console.log('conflictMap-->', JSON.stringify(conflictMap));

                const conflictKey = `${driver.id}-${dateStr}`;
                console.log('conflictKey-->', JSON.stringify(conflictKey));
                const conflict = conflictMap[conflictKey] || {};
                console.log('conflictMap-->', JSON.stringify(conflictMap));
                const hasConflict = conflict.hasDepotConflict || conflict.multiDSPConflict ? true : false;
                const conflictReason = conflict.hasDepotConflict ? conflict.depotConflictReason : conflict.multiDSPConflict ? conflict.multiDSPConflictReason : null;
                if (hasConflict) {
                    actionable = false;
                }
                cells.push({
                    key: `${driver.id}-${dateStr}`,
                    date: dateStr,
                    class: actionable && !conflict.hasDepotConflict && !conflict.multiDSPConflict ? 'cell' : 'cell status-unavailable',
                    class: actionable ? 'cell' : 'cell status-unavailable',
                    segments: [],
                    actionable,
                    unavailableReason,
                    unavailableType,
                    driverAvailable: unavailableType != null ? false : driverAvailable,
                    showCreateROTABtn: actionable && isStandByDriver == false ? true : false,
                    showStandByDriver: true,
                    stnadByValue: isStandByDriver,
                    hasSegments: false,
                    hasConflict: hasConflict,
                    conflictReason: conflictReason,
                    segmentStyleClass: isStandByDriver ? 'segment_cell_standby' : actionable ? 'segment_cell' : 'segment_cell_unavailable'

                });
                console.log('cells-->', JSON.stringify(cells));


            }

            return {
                key: driver.id,
                driver: driver.name,
                client: driver.client,
                cells,
                actionsKey: `${driver.id}-actions`,
                payKey: `${driver.id}-pay`,
                payments: paymentsMap[driver.id] || [], // <-- Add this line
                showPayEditbBtn: !(paymentsMap[driver.id]?.Paid__c),
                showPayDeleteBtn: !(paymentsMap[driver.id]?.Paid__c),
                confirmHandler: () => this.confirmWeek(driver.id),
                addPayHandler: () => this.callAdditionalPayment(driver.id, 'Additional Payment'),
                addDeductionHandler: () => this.callAdditionalPayment(driver.id, 'Additional Deduction'),
                canAddPayment: true,
                canAddDeduction: false,
            };
        });
    }

    compareDates(currentWeekDate, comparedDate) {
        const currentTime = new Date(currentWeekDate.getFullYear(), currentWeekDate.getMonth(), currentWeekDate.getDate());
        const comparedTime = new Date(comparedDate.getFullYear(), comparedDate.getMonth(), comparedDate.getDate());
        return currentTime.getTime() - comparedTime.getTime();
    }

    setupInfinite(scroller, sentinel) {

        if (window.IntersectionObserver && typeof window.IntersectionObserver === 'function') {
            this._io = new window.IntersectionObserver(
                entries => entries.forEach(e => {
                    if (e.isIntersecting) this.fetchNextPage(false);
                }), {
                    root: scroller,
                    rootMargin: '0px 0px 200px 0px',
                    threshold: 0
                }
            );
            this._io.observe(sentinel);
            return;
        }
        const THRESHOLD = 200;
        this._scrollHandler = () => {
            if (this.isFetching || !this.hasMore) return;
            const nearBottom = scroller.scrollTop + scroller.clientHeight >= scroller.scrollHeight - THRESHOLD;
            if (nearBottom) this.fetchNextPage(false);
        };
        scroller.addEventListener('scroll', this._scrollHandler);
    }

    async fetchAndApplyAssignments(driverIds = [], weekStartDate, weekEndDate) {

        try {
            console.log('this.mcAccountId-->', this.mcAccountId);
            console.log('this.selectedEndUser-->', this.selectedEndUser);
            console.log('this.selectedDepot-->', this.selectedDepot);
            console.log('driverIds-->', driverIds);
            console.log('weekStartDate-->', weekStartDate);
            console.log('weekEndDate-->', weekEndDate);

            const response = await getWeeklyAssignments({
                mainContractorId: this.mcAccountId,
                endUserId: this.selectedEndUser,
                depotId: this.selectedDepot,
                driverIds: driverIds,
                weekStartDate: weekStartDate,
                weekEndDate: weekEndDate,
                pageSize: this.pageSize,
                offsetSize: this.nextOffset
            });
            console.log('response-->', JSON.stringify(response));
            if (!response || response.length === 0) {
                return;
            }


            this.applyAssignmentList(response || []);
            this.rotaAssignmentList = response;

        } catch (error) {
            console.error('Error fetching assignments:', error);
        }
    }

    applyAssignmentList(rows) {
        const byCell = new Map();
        const today = new Date();
        rows.forEach(row => {
            console.log('row.Status__c-->', JSON.stringify(row.Status__c));

            //const driverAccountId = row.Application__c;
            const appId = row.Application__c; //this.accountToAppId.get(driverAccountId) || driverAccountId;
            const dateStr = row.Date__c;
            
            if (!appId || !dateStr) return;
            const key = `${appId}|${dateStr}`;
            const seg = {
                assignmentId: row.Id,
                vehicleReg: row.Vehicle__r ? row.Vehicle__r.VIN__c : '',
                vehicleName: row.Vehicle__r ? row.Vehicle__r.Name : '',
                vehicleRegId: row.Vehicle__c,
                vehicleFleetStatus: row.Vehicle__r?.Fleet_Status__c,
                routeCode: row.RouteHour__r ? row.RouteHour__r.Name : '',
                routeCodeId: row.RouteHour__c,
                endUser: row.End_User__r ? row.End_User__r.Id : '',
                depot: row.Depot__r ? row.Depot__r.Id : '',
                fuelCard: row.FuelCardGiven__c,
                fuelLast4: row.FuelCardLast4__c || '',
                deviceAllocated: row.Is_Device_Allocated__c,
                deviceNumber: row.Device_Number__c,
                startTime: this.toInputTime(row.Start_TIme__c),
                endTime: this.toInputTime(row.End_Time__c),
                status: row.Status__c || '',
                showConfirmButton: row.Paid__c ? false : (row.Status__c === 'Planned') && (row.Vehicle__r ? row.Vehicle__r.Fleet_Status__c != 'Unavailable' : true),
                showEditButton: row.Paid__c ? false : true,
                driverAvailable: row.Available__c ? true : false,
                reasonUnavailable: row.Available__c ? '' : row.AvailabilityReason__c,
                standby: row.Stand_By__c,
                editDisabled: row.Available ? false : true,
                confirmedDisabled: row.Available ? false : true,
                isVehicleAvaliable: row.Vehicle__r ? row.Vehicle__r.Fleet_Status__c != 'Unavailable' ? true : false : true,
                cssStyle: (() => {
                    const isPast = dateStr <= today;
                    const isConfirmed = row.Status__c === 'Confirmed';
                    const isPaid = row.Paid__c;
                    const vehicleUnavailable = row.Vehicle__r && row.Vehicle__r.Fleet_Status__c === 'Unavailable';
                    if (row.Vehicle__r && (vehicleUnavailable && !isPast && !isConfirmed)) {
                        return 'background: var(--VehExp-bg); border: 1px solid var(--VehExp-border);'; //  vehicle unavailable
                    } else if (!row.Available) {
                        return 'background: var(--Draft-bg); border: 1px solid var(--Draft-border);'; // driver unavailable
                    } else {
                        return `background: var(--${row.Status__c}-bg); border: 1px solid var(--${row.Status__c}-border);`;
                    }
                })()
            };
            console.log('seg-->', JSON.stringify(seg));

            if (!byCell.has(key)) byCell.set(key, []);
            byCell.get(key).push(seg);
        });

        byCell.forEach((segments, key) => {
            const [appId, dateStr] = key.split('|');
            this.assignments = {
                ...this.assignments,
                [key]: {
                    segments
                }
            };
            this.paintCell(appId, dateStr, segments);
        });
    }

    ensureSegmentShape(driverId, dateStr, segment, index) {

        //const confirmed = !!s.confirmed;
        return {
            ...segment,
            key: segment.key || `${driverId}-${dateStr}-seg${index}`,
            // keep existing CSS if present; else compute from confirmed
            css: segment.confirmed ? 'segment' : 'segment confirmed_green',
            // derive display labels
            fuelLabel: segment.fuelLabel ?? (segment.fuelCard ? 'Fuel ✓' : 'Fuel ✗'),
            hours: segment.hours ?? segment.routeHours ?? ''
        };
    }


    createInputROTAForm(driverId, driverName, dateStr, segIndex = null) {

        this.modalCtx = {
            driverId,
            driverName,
            dateStr,
            segIndex
        };

        const driverRecord = this.originalData.find(row => row.Id === driverId);

        this.modalEndUserOptions = this.setOptionsForDriver(driverRecord?.End_User_Name__c, this.endUserOptions);
        this.modalDepotOptions = this.setOptionsForDriver(driverRecord?.Depot_Name__c, this.depotOptions);

        const assignmentKey = `${driverId}|${dateStr}`;

        const existingSegment = segIndex != null ? this.assignments[assignmentKey]?.segments?.[segIndex] : null;

        if (existingSegment != null) {
            this.isFuelCard = existingSegment.fuelCard ? true : false;
            this.isDeviceAllocated = existingSegment.deviceAllocated ? true : false;;
        }


        this.rotaInputForm = existingSegment ? {
            vehicleReg: existingSegment.vehicleReg || '',
            vehicleName: existingSegment.vehicleName || '',
            vehicleRegId: existingSegment.vehicleRegId || '',
            endUser: existingSegment.endUser || '',
            routeCode: existingSegment.routeCode || '',
            routeCodeId: existingSegment.routeCodeId || '',
            depot: existingSegment.depot || '',
            fuelCard: existingSegment.fuelCard || false,
            fuelLast4: existingSegment.fuelLast4 || '',
            deviceAllocated: existingSegment.deviceAllocated || false,
            deviceNumber: existingSegment.deviceNumber || '',
            startTime: this.toInputTime(existingSegment.startTime),
            endTime: this.toInputTime(existingSegment.endTime)
        } : {
            vehicleReg: '',
            vehicleName: '',
            vehicleRegId: null,
            endUser: '',
            routeCode: '',
            routeCodeId: '',
            depot: '',
            fuelCard: false,
            fuelLast4: '',
            deviceAllocated: false,
            deviceNumber: '',
            startTime: '',
            endTime: ''
        };
        const [year, month, day] = dateStr.split('-').map(Number);
        //const pretty = new Date(y, m - 1, d).toDateString();
        this.modalTitle = `${driverName} — ${new Date(year, month - 1, day).toDateString()}`;
        this.isROTAInputModalOpen = true;
    }

    setOptionsForDriver(data, optionsList) {
        if (!data || !optionsList) {
            return [];
        }

        const names = data
            .split(',')
            .map(item => item.trim())
            .filter(Boolean);

        return optionsList.filter(opt =>
            names.includes(opt.label)
        );
    }

    formatDatetoSF(dateInput) { // "07/09/2025"
        const [day, month, year] = dateInput.split('/');
        const sfDateStr = `${year}-${month}-${day}`; // "2025-09-07"
        return sfDateStr;
    }

    fmtDate(inputDate, sfFormat) { // Convert "Sun Sep 07 2025 00:00:00 GMT+0530 (India Standard Time)" TO "2025-09-07"||"07/09/2025"
        const year = inputDate.getFullYear();
        const month = String(inputDate.getMonth() + 1).padStart(2, '0');
        const date = String(inputDate.getDate()).padStart(2, '0');
        if (sfFormat) {
            return `${year}-${month}-${date}`;
        }
        return `${date}/${month}/${year}`;
    }

    clampToBounds(date) {
        const time = date.getTime();
        return new Date(Math.min(Math.max(time, this.minWeekStart.getTime()), this.maxWeekStart.getTime()));
    }

    convertToDateObj(dateStr) {
        // dateStr = "14/09/2025" TO "Sun Sep 07 2025 00:00:00 GMT+0530 (India Standard Time)"
        const [day, month, year] = dateStr.split('/').map(Number);
        return new Date(year, month - 1, day);
    }

    formatDate(date, withTime) {
        if (date == null || date == undefined) {
            return '-';
        }

        if (withTime) {
            return new Date(date).toLocaleString('en-GB', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                hour12: false
            });
        } else {
            return new Date(date).toLocaleString('en-GB', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour12: false
            });
        }
    }

    addDays(date, nDays) {
        const dateVar = new Date(date);
        dateVar.setDate(dateVar.getDate() + nDays);
        dateVar.setHours(0, 0, 0, 0);
        return dateVar;
    }
    startOfWeek(date) {
        const dateVar = new Date(date);
        const day = dateVar.getDay();
        dateVar.setDate(dateVar.getDate() - day);
        dateVar.setHours(0, 0, 0, 0);
        return dateVar;
    }

    convertToApexTimeFormat(input) {
        if (!input) return '';
        const normalized = String(input).trim().split('.')[0];

        const m = /^(\d{1,2}):(\d{2})(?::(\d{2}))?$/.exec(normalized);
        if (!m) return '';

        const hh = String(Math.min(Math.max(parseInt(m[1], 10), 0), 23)).padStart(2, '0');
        const mm = String(Math.min(Math.max(parseInt(m[2], 10), 0), 59)).padStart(2, '0');
        const ss = String(m[3] ? Math.min(Math.max(parseInt(m[3], 10), 0), 59) : 0).padStart(2, '0');

        return `${hh}:${mm}:${ss}`;
    }

    confirmDayUI(dateStr, statusMap = {}, vehicleStatusMap = {}) {
        (this.drivers || []).forEach(driver => {
            const rowDriverId = driver.id;
            const key = `${rowDriverId}|${dateStr}`;
            const pack = this.assignments[key];
            if (!pack || !pack.segments || !pack.segments.length) return;

            const updatedSegment = pack.segments.map(segment => {
                const segStatus = statusMap[segment.assignmentId?.trim()] || segment.status;
                const vehicleStatus = vehicleStatusMap[segment.assignmentId?.trim()] || 'Available';
                return {
                    ...segment,
                    showConfirmButton: false,
                    style: segStatus,
                    status: segStatus,
                    cssStyle: (() => {
                        if (vehicleStatus === 'Unavailable') {
                            return 'background: var(--VehExp-bg); border: 1px solid var(--VehExp-border);'; //  vehicle unavailable
                        } else {
                            return `background: var(--${segStatus}-bg); border: 1px solid var(--${segStatus}-border);`;
                        }
                    })()


                };
            });
            console.log('updatedSegment-->', updatedSegment);
            
            this.assignments = {
                ...this.assignments,
                [key]: {
                    segments: updatedSegment
                }
            };
            this.paintCell(rowDriverId, dateStr, updatedSegment);
        });
    }




    //==========================================================================//    




    /* ---------- Server paging ---------- */


    // resetAndFetch() {
    //     this.originalData = [];
    //     this.drivers = [];
    //     this.visibleRows = [];
    //     this.nextOffset = 0;
    //     this.hasMore = true;
    //     this.accountToAppId.clear();
    //     this.fetchNextPage(true);
    // }




    /* ---------- Row build (week-aware) ---------- */


    //------------------ Vehicle Filter -------------------------------------------//

    handleVehicleFocus() {
        console.log('handleVehicleFocus-->', this.vehicleOptions);
        // If already have options, show them
        this.showVehicleMenu = this.vehicleOptions.length > 0;
        // If nothing loaded yet, fetch initial list
        if (!this.vehicleOptions.length) {
            this.fetchVehicles('');
        }
    }

    handleVehicleBlur() {
        console.log('handleVehicleBlur');
        // Delay hiding so option click can register first
        this._vehBlurTimer = setTimeout(() => {
            this.showVehicleMenu = false;
        }, 200);
    }

    handleVehicleInput(event) {
        console.log('handleVehicleInput');
        const searchName = event.target.value || '';
        this.vehicleOptions = [];
        this.rotaInputForm = {
            ...this.rotaInputForm,
            vehicleName: '',
            vehicleReg: searchName,
            vehicleRegId: '' // reset id on typing
        };

        // When empty → hide menu + clear options
        if (!searchName.trim()) {
            this.vehicleOptions = [];
            this.showVehicleMenu = false;
            return;
        }

        // Debounce search to avoid too many Apex calls
        console.log('handleVehicleInput-->', searchName);
        window.clearTimeout(this._vehDebounce);
        this._vehDebounce = setTimeout(() => this.fetchVehicles(searchName), 250);
        console.log('this._vehDebounce-->', this._vehDebounce);

    }

    async fetchVehicles(searchName) {
        this.vehicleLoading = true;
        try {
            const vehiclelist = await searchVehiclesByVin({
                vehicleSearchName: searchName,
                limitSize: 10
            });

            // Convert Apex result to dropdown-friendly format
            this.vehicleOptions = (vehiclelist || []).map(r => ({
                label: r.VIN__c, // visible VIN
                value: r.Id, // Id
                name: r.Name, // vehicle name
                meta: [r.Status__c, r.Depot_Location__r?.Name]
                    .filter(Boolean)
                    .join(' • ') // extra info if needed
            }));

            console.log('fetchVehicles ', this.vehicleOptions);

            this.showVehicleMenu = this.vehicleOptions.length > 0;
        } catch (err) {
            console.error('searchVehiclesByVin failed', err);
            this.vehicleOptions = [];
            this.showVehicleMenu = false;
        } finally {
            this.vehicleLoading = false;
        }
    }

    selectVehicleOption(e) {

        window.clearTimeout(this._vehBlurTimer);
        const vehicleId = e.currentTarget.dataset.value; // Id
        const vin = e.currentTarget.dataset.label;
        const name = e.currentTarget.dataset.name; // VIN

        this.rotaInputForm = {
            ...this.rotaInputForm,
            vehicleRegId: vehicleId, // for Apex
            vehicleReg: vin, // show VIN
            vehicleName: name // show VIN
        };
        this.showVehicleMenu = false;
        //this.rotaInputForm['vehicleReg'] = value;
        this.revalidateInput('vehicleReg',vin );

    }
    // revalidate specific lightning-input by data-field or name
		revalidateInput(fieldName, value) {
				const input = this.template.querySelector(`[data-field="${fieldName}"]`);
				input.value = value;
				input.setCustomValidity(''); // clear any custom error
    		input.reportValidity();   
		}


    //------------------ Vehicle Filter END-------------------------------------------//

    paintCell(driverId, dateStr, segments = []) {
        console.log('segments-->', segments);
        
        const uiSegs = (segments || []).map((segment, index) => {
            return this.ensureSegmentShape(driverId, dateStr, segment, index);
        });
        console.log('uiSegs-->', JSON.stringify(uiSegs));
        
        const newClass = uiSegs.length === 0 ? 'cell' : (uiSegs.every(x => !!x.confirmed) ? 'cell' : 'cell');
        const applyTo = rows => (rows || []).map(r => {
            if (r.key !== driverId) return r;
            const cells = (r.cells || []).map(c => c.date === dateStr ? {
                ...c,
                segments: uiSegs,
                class: newClass,
                hasSegments: (segments || []).filter(seg => seg.standby === false).length > 0 ? true : false,
                showStandByDriver: (segments || []).filter(seg => seg.standby === false).length > 0 ? false : true,
            } : c);
            console.log('cells-paintcell->', JSON.stringify(cells));
            
            return {
                ...r,
                cells,
                canAddDeduction: cells.some(c =>
                        (c.segments || []).some(seg => seg.status === 'Confirmed')
                    )
            };
        });
        this.rows = applyTo(this.rows);
        this.visibleRows = applyTo(this.visibleRows);
        console.log('this.visibleRows-->', JSON.stringify(this.visibleRows) );
        

    }


    get isEditingExistingSeg() {
        return Number.isInteger(this?.modalCtx?.segIndex);
    }
    cellKey(driverId, dateStr) {
        return `${driverId}|${dateStr}`;
    }

    getCellSegments(driverId, dateStr) {
        const pack = this.assignments[this.cellKey(driverId, dateStr)];
        return pack?.segments ? [...pack.segments] : [];
    }

    setCellSegments(driverId, dateStr, nextSegs) {
        const key = this.cellKey(driverId, dateStr);
        const next = {
            ...this.assignments,
            [key]: {
                segments: nextSegs
            }
        };
        if (!nextSegs.length) {
            delete next[key];
        }
        this.assignments = next;
    }

    // ----- Route Filters ------------------------------------------------//

    handleRouteFocus() {
        // If already loaded, just show them
        this.showRouteMenu = this.routeOptions.length > 0;

        // If not loaded yet, fetch default list
        if (!this.routeOptions.length) {
            this.fetchRoutes('');
        }
    }
    handleRouteBlur() {

        // Delay hiding so click can register
        this._routeBlurTimer = setTimeout(() => {
            this.showRouteMenu = false;
        }, 200);
    }

    handleRouteInput(event) {
        const searchKey = event.target.value || '';
        this.routeOptions = [];
        // Reset Id while typing
        this.rotaInputForm = {
            ...this.rotaInputForm,
            routeCode: searchKey,
            routeCodeId: ''
        };

        if (!searchKey.trim()) {
            this.routeOptions = [];
            this.showRouteMenu = false;
            return;
        }

        // Debounce Apex call
        window.clearTimeout(this._debouncedRouteFetchTimer);
        this._debouncedRouteFetchTimer = setTimeout(() => this.fetchRoutes(searchKey), 250);
    }

    async fetchRoutes(searchKey) {
        this.routeLoading = true;
        try {
            const raw = await searchRoutes({
                searchKey,
                limitSize: 10,
                mainContractorId: this.mcAccountId
            });

            // Convert Apex results for dropdown
            this.routeOptions = (raw || []).map(r => ({
                label: r.Name, // show route name
                value: r.Id
            }));

            this.showRouteMenu = this.routeOptions.length > 0;
            console.log('fetchRoutes', this.routeOptions);
        } catch (err) {
            console.error('searchRoutes failed', err);
            this.routeOptions = [];
            this.showRouteMenu = false;
        } finally {
            this.routeLoading = false;
        }
    }

    selectRouteOption(e) {
        window.clearTimeout(this._routeBlurTimer);

        const id = e.currentTarget.dataset.value;
        const label = e.currentTarget.dataset.label;

        // Update form
        this.rotaInputForm = {
            ...this.rotaInputForm,
            routeCodeId: id, // for Apex
            routeCode: label // show in input
        };

        this.showRouteMenu = false;

        // Optional: notify parent like Vehicle
        this.dispatchEvent(new CustomEvent('routechange', {
            detail: {
                id,
                label
            }
        }));

        console.log('Selected Route:', this.rotaInputForm);
        this.revalidateInput('routeCode',label );
    }

    // ----- Route Filters END ------------------------------------------------//

    get isFuelInputDisabled() {
        return !this.rotaInputForm.fuelCard;
    }

    get weekStartIso() {
        return this.fmtDate(this.currentWeekStart, true);
    }
    get weekEndIso() {
        return this.fmtDate(this.addDays(this.currentWeekStart, 6), true);
    }

    toInputTime(sfTime) {
        if (sfTime === null || sfTime === undefined || sfTime === '') return '';

        const s = String(sfTime).trim();

        // 1) Milliseconds since midnight (number or numeric string)
        if (typeof sfTime === 'number' && Number.isFinite(sfTime)) {
            return this.msToHHMM(sfTime);
        }
        if (/^\d+$/.test(s)) { // numeric string
            return this.msToHHMM(parseInt(s, 10));
        }

        // 2) ISO/datetime/time string → extract HH:mm
        const m = s.match(/(?:T|^)(\d{2}):(\d{2})(?::\d{2}(?:\.\d{3}Z)?)?/);
        if (m) return `${m[1]}:${m[2]}`;

        return '';
    }

    msToHHMM(ms) {
        const totalSeconds = Math.floor(ms / 1000);
        const hh = Math.floor(totalSeconds / 3600) % 24;
        const mm = Math.floor((totalSeconds % 3600) / 60);
        return `${String(hh).padStart(2, '0')}:${String(mm).padStart(2, '0')}`;
    }




    resetStateForNewSearch() {
        // paging
        this.nextOffset = 0;
        this.hasMore = true;
        this.isFetching = false;
        this.noDriversFound = false;

        // data
        this.originalData = [];
        this.drivers = [];
        this.visibleRows = [];
        this.rows = [];

        // cell cache (segments) + mapping
        this.assignments = {};
        this.accountToAppId = new Map();
        this.driverToAccountId = new Map();
    }

    handleEditPayment(event) {
        const paymentId = event.currentTarget.dataset.id;
        const row = this.visibleRows.find(r =>
            (r.payments || []).some(paymentData => paymentData.Id === paymentId)
        );
        const payment = row.payments.find(paymentData => paymentData.Id === paymentId);

        this.selectedDriverId = row.key;
        this.selectedPaymentType = payment.Type__c;
        this.selectedPaymentRecord = {
            ...payment
        };
        console.log('handleEditPayment selectedPaymentRecord-->', this.selectedPaymentRecord);
        
        this.openAdditionalpaymentModal = true;
    }

    handleDeletePayment(event) {
        const paymentId = event.currentTarget.dataset.id; // get record Id
        console.log('handleDeletePayment paymentId-->', paymentId);
        
        if (!paymentId) return;
        console.log('OUTPUT : this.visibleRows', this.visibleRows);
        this.visibleRows = this.visibleRows.map(row => {
            if (row.payments) {
                row.payments = row.payments.map(payment => {
                    if (payment.Id === paymentId) {
                        return {
                            ...payment,
                            isPaymentSpinner: true
                        };
                    }
                    return payment;
                });
            }
            return row;
        });
        console.log('OUTPUT : this.visibleRows @@@', this.visibleRows);

        deletePaymentAdjustment({
                recordId: paymentId
            })
            .then((res) => {
                if (res.error) {
                    this.showToastMessage('Error', res.error, 'error');

                    // reset spinner to false
                    this.visibleRows = this.visibleRows.map(row => {
                        if (row.payments) {
                            row.payments = row.payments.map(paymentData => {
                                if (paymentData.Id === paymentId) {
                                    return {
                                        ...paymentData,
                                        isPaymentSpinner: false
                                    };
                                }
                                return paymentData;
                            });
                        }
                        return row;
                    });
                } else {
                    this.showToastMessage('Success', 'Record deleted successfully!', 'success');

                    // Remove record and also reset spinner
                    this.visibleRows = this.visibleRows.map(row => {
                        if (row.payments) {
                            row.payments = row.payments
                                .filter(paymentData => paymentData.Id !== paymentId)
                                .map(paymentData => ({
                                    ...paymentData,
                                    isPaymentSpinner: false
                                }));
                        }
                        return row;
                    });
                }
            })
            .catch((err) => {
                console.error(err);
                this.showToastMessage('Error', 'Unexpected error while deleting.', 'error');

                // reset spinner on error
                this.visibleRows = this.visibleRows.map(row => {
                    if (row.payments) {
                        row.payments = row.payments.map(paymentData => {
                            if (paymentData.Id === paymentId) {
                                return {
                                    ...paymentData,
                                    isPaymentSpinner: false
                                };
                            }
                            return paymentData;
                        });
                    }
                    return row;
                });
            });


    }

    showToastMessage(title, message, variant = 'info') {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    populateForm(result) {
        const r = result.recordData;
        this.rotaInputForm = {
            ...this.rotaInputForm, // keep old values if not overwritten
            vehicleReg: r.Vehicle__r?.VIN__c,
            vehicleName: r.Vehicle__r?.Name,
            vehicleRegId: r.Vehicle__c,
            vehicleFleetStatus: r.Vehicle__r?.Fleet_Status__c,
            endUser: r.End_User__c,
            routeCode: r.RouteHour__r?.Name,
            routeCodeId: r.RouteHour__c,
            depot: r.Depot__c,
            fuelCard: r.FuelCardGiven__c,
            fuelLast4: r.FuelCardLast4__c,
            deviceAllocated: r.Is_Device_Allocated__c,
            deviceNumber: r.Device_Number__c,
            startTime: this.toInputTime(r.Start_TIme__c),
            endTime: this.toInputTime(r.End_Time__c),
            mainContractorId: r.DSP__c,
            weekStartDate: this.formatDate(r.Week_Start_Date__c),
            weekEndDate: this.formatDate(r.Week_End_Date__c),
            driverId: r.Driver__c,
            rotaDate: r.Date__c,
            assignmentId: r.Id,
            assignmentName: r.Name,
            status: r.Status__c,
            standBy: r.Stand_By__c,
            paid: r.Paid__c
        };
    }


}